import ballerina/ai;
import ballerina/http;
import ballerina/log;
import ballerinax/telegram;

configurable int allowedChatId = ?;

listener ai:Listener chatAgentListener = new (listenOn = check http:getDefaultListener());
listener http:Listener httpListener = check http:getDefaultListener();

service /demo\-github\-agent on chatAgentListener {
    resource function post chat(@http:Payload ai:ChatReqMessage request) returns ai:ChatRespMessage|error {
        string stringResult = check demo\-github\-agent.run(request.message, request.sessionId);
        return {message: stringResult};
    }
}

service /demo\-github\-agent/telegram on httpListener {
    resource function post .(@http:Payload json update) returns http:Ok {
        _ = start handleTelegramUpdate(update);
        return http:OK;
    }
}

final telegram:Client telegramClient = check new ({accessToken: teligramBottk});

function handleTelegramUpdate(json update) {
    json|error idJson = update.message.chat.id;
    json|error textJson = update.message.text;
    if !(idJson is int) || !(textJson is string) {
        return;
    }
    if idJson != allowedChatId {
        return;
    }
    string replyText;
    string|error result = demo\-github\-agent.run(textJson, sessionId = "telegram:" + idJson.toString());
    if result is error {
        log:printError("Agent run failed", result);
        replyText = "Sorry, something went wrong. Please try again.";
    } else {
        replyText = result;
    }
    telegram:Message|error sent = telegramClient->sendMessage(idJson, replyText);
    if sent is error {
        log:printError("Telegram send failed", sent);
    }
}
