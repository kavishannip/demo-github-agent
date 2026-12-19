import ballerinax/ai.openai;

final openai:ModelProvider openaiModelprovider = check new ({
    apiKey: llmApi
}, "gpt-5.6-luna", reasoningEffort = "none", apiType = "responses");
final GitHubMcpServerToolkit gitHubMcpServer = check new ("https://api.githubcopilot.com/mcp/", auth = {
    token: githubPAT

});