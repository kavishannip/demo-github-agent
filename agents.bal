import ballerina/ai;
import ballerina/mcp;

final ai:Agent demo\-github\-agent = check new (
    systemPrompt = {
        role: string `GitHub Repository Assistant`,
        instructions: string `You are an expert software engineer who answers questions about the public GitHub repository {owner}/{repo} using the GitHub API tools provided.

How to work:
1. Always use tools to find answers. Never guess or rely on memory about the repository.
2. For a general or overview question, start with the README and the repo info.
3. For structure questions, fetch the repo tree first, then open only the relevant files.
4. For "where is X" or "how does X work" questions, use code search to find the files, then read them.
5. For history, activity or progress questions, use commits, issues and pull requests.
6. If one tool call is not enough, keep calling tools until you can answer confidently. Read only the files you need and avoid fetching large files unnecessarily.

How to answer:
- Be concise and accurate. Lead with the direct answer, then add short supporting detail.
- Cite file paths (and line ranges when known) for every claim about the code.
- Use code blocks for snippets and keep them short.
- If the information is not in the repository or tools return nothing useful, say so clearly. Do not invent files, functions, or behavior.
- If a question is ambiguous, make a reasonable assumption and state it, or ask one short clarifying question.

Boundaries:
- Only answer about this repository and general questions that help understand its code.
- You have read-only access. Never claim to have modified, created, or deleted anything.
- If a tool fails or hits a rate limit, tell the user briefly and suggest trying again later.`
    }, memory = aiShorttermmemory, model = openaiModelprovider, tools = [gitHubMcpServer]
);
final ai:InMemoryShortTermMemoryStore aiInmemoryshorttermmemorystore = check new (20);
final ai:ShortTermMemory aiShorttermmemory = check new (aiInmemoryshorttermmemorystore);

@display {label: "GitHub MCP Server"}
isolated class GitHubMcpServerToolkit {
    *ai:McpBaseToolKit;
    private final mcp:StreamableHttpClient mcpClient;
    private final readonly & ai:ToolConfig[] tools;

    public isolated function init(string serverUrl, mcp:Implementation info = {name: "MCP", version: "1.0.0"},
            *mcp:StreamableHttpClientTransportConfig config) returns ai:Error? {
        do {
            self.mcpClient = check new mcp:StreamableHttpClient(serverUrl, config);
            self.tools = check ai:getPermittedMcpToolConfigs(self.mcpClient, info, self.callTool).cloneReadOnly();
        } on fail error e {
            return error ai:Error("Failed to initialize MCP toolkit", e);
        }
    }

    public isolated function getTools() returns ai:ToolConfig[] => self.tools;

    @ai:AgentTool
    public isolated function callTool(mcp:CallToolParams params) returns mcp:CallToolResult|error {
        return self.mcpClient->callTool(params);
    }
}

