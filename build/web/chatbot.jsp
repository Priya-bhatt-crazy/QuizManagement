<%@page contentType="text/html" pageEncoding="UTF-8"%>
<div class="chatbot-container">
    <div class="chatbot-header" onclick="toggleChatbot()">
        <i class="fas fa-robot"></i>
        <span>Quiz Assistant</span>
        <i class="fas fa-chevron-down" id="chatbot-toggle-icon"></i>
    </div>
    <div class="chatbot-body" id="chatbot-body">
        <div class="chatbot-messages" id="chatbot-messages">
            <div class="message bot-message">
                Hello! I'm your Quiz Assistant. How can I help you today?
            </div>
        </div>
        <div class="chatbot-input">
            <input type="text" id="chatbot-input" placeholder="Type your message...">
            <button onclick="sendMessage()">
                <i class="fas fa-paper-plane"></i>
            </button>
        </div>
    </div>
</div>

<style>
    .chatbot-container {
        position: fixed;
        bottom: 20px;
        right: 20px;
        width: 300px;
        background: white;
        border-radius: 10px;
        box-shadow: 0 0 20px rgba(0,0,0,0.1);
        z-index: 1000;
    }

    .chatbot-header {
        background: #4b6cb7;
        color: white;
        padding: 15px;
        border-radius: 10px 10px 0 0;
        cursor: pointer;
        display: flex;
        align-items: center;
        justify-content: space-between;
    }

    .chatbot-header i.fa-robot {
        font-size: 24px;
        margin-right: 10px;
    }

    .chatbot-body {
        height: 400px;
        display: flex;
        flex-direction: column;
    }

    .chatbot-messages {
        flex-grow: 1;
        padding: 15px;
        overflow-y: auto;
    }

    .message {
        margin-bottom: 10px;
        padding: 10px;
        border-radius: 10px;
        max-width: 80%;
    }

    .bot-message {
        background: #f0f2f5;
        margin-right: auto;
    }

    .user-message {
        background: #4b6cb7;
        color: white;
        margin-left: auto;
    }

    .chatbot-input {
        padding: 15px;
        border-top: 1px solid #eee;
        display: flex;
        gap: 10px;
    }

    .chatbot-input input {
        flex-grow: 1;
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 5px;
    }

    .chatbot-input button {
        background: #4b6cb7;
        color: white;
        border: none;
        padding: 8px 15px;
        border-radius: 5px;
        cursor: pointer;
    }

    .chatbot-input button:hover {
        background: #3a5a9c;
    }
</style>

<script>
    let isChatbotOpen = true;

    function toggleChatbot() {
        const body = document.getElementById('chatbot-body');
        const icon = document.getElementById('chatbot-toggle-icon');
        isChatbotOpen = !isChatbotOpen;
        body.style.display = isChatbotOpen ? 'flex' : 'none';
        icon.className = isChatbotOpen ? 'fas fa-chevron-down' : 'fas fa-chevron-up';
    }

    function sendMessage() {
        const input = document.getElementById('chatbot-input');
        const message = input.value.trim();
        
        if (message) {
            addMessage(message, 'user');
            input.value = '';
            
            // Simulate bot response
            setTimeout(() => {
                const response = getBotResponse(message);
                addMessage(response, 'bot');
            }, 500);
        }
    }

    function addMessage(text, sender) {
        const messages = document.getElementById('chatbot-messages');
        const messageDiv = document.createElement('div');
        messageDiv.className = `message ${sender}-message`;
        messageDiv.textContent = text;
        messages.appendChild(messageDiv);
        messages.scrollTop = messages.scrollHeight;
    }

    function getBotResponse(message) {
        const lowerMessage = message.toLowerCase();
        
        if (lowerMessage.includes('hello') || lowerMessage.includes('hi')) {
            return "Hello! How can I help you with the quiz system today?";
        }
        else if (lowerMessage.includes('how to') && lowerMessage.includes('quiz')) {
            return "To take a quiz, first log in to your account, then browse available quizzes and click on one to start. You'll have a limited time to complete it.";
        }
        else if (lowerMessage.includes('score') || lowerMessage.includes('result')) {
            return "You can view your quiz scores and results in your dashboard after completing a quiz. The system will show you your score and which questions you got right or wrong.";
        }
        else if (lowerMessage.includes('create') && lowerMessage.includes('quiz')) {
            return "To create a quiz, you need to be logged in as an admin. Go to the admin dashboard and use the 'Create Quiz' option to add questions and set up your quiz.";
        }
        else if (lowerMessage.includes('time') || lowerMessage.includes('duration')) {
            return "Each quiz has a specific time limit that will be shown before you start. Make sure to complete all questions within the given time.";
        }
        else if (lowerMessage.includes('help')) {
            return "I can help you with:\n- How to take quizzes\n- Viewing your scores\n- Creating quizzes (for admins)\n- Quiz time limits\n- General system navigation";
        }
        else {
            return "I'm not sure about that. You can ask me about how to take quizzes, view scores, or create quizzes. Type 'help' for more options.";
        }
    }

    // Handle Enter key in input
    document.getElementById('chatbot-input').addEventListener('keypress', function(e) {
        if (e.key === 'Enter') {
            sendMessage();
        }
    });
</script> 