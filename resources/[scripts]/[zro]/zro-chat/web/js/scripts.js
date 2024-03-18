window.onload = function() {
    const DebugMode = true;
    const Command = {};
    const Chat = {};
    var commandInput = document.getElementById('chat-input-text-input');
    var clearChatButton = document.getElementById("clear-chat-button");
    var chatMsgContainer = document.getElementById('chat-container');
    let suggestions = [];
    let Commands = {
        ["admin"]: {
            argsRequired: 2,
            args: {
                0: {
                    title: "Number",
                    description: "The Player's Id"
                },
                1: {
                    title: "True or False",
                    description: "Should Give Admin?"
                },
            },
            permissionLevel: "admin",
            description: "Open the admin menu",
        },
        ["adeer"]: {
            argsRequired: 2,
            args: {
                0: {
                    title: "Id",
                    description: "A Player Id"
                },
                1: {
                    title: "True | False",
                    description: "Should Give Admin?"
                },
            },
            permissionLevel: "admin",
            description: "Open the admin menu",
        },
        ["adeereee"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Spawn a Deer in front of player.",
            suggestions: {
                [0]: "Player to Spawn Deer In Front Of"
            }
        },
        ["adeeeeer"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Spawn a Deer in front of player.",
            suggestions: {
                [0]: "Player to Spawn Deer In Front Of"
            }
        },
        ["adeeeeeer"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Spawn a Deer in front of player.",
            suggestions: {
                [0]: "Player to Spawn Deer In Front Of"
            }
        },

        ["adeeer"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Spawn a Deer in front of player.",
            suggestions: {
                [0]: "Player to Spawn Deer In Front Of"
            }
        },
        ["adeereeeeeee"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Spawn a Deer in front of player.",
            suggestions: {
                [0]: "Player to Spawn Deer In Front Of"
            }
        },
        ["ass"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Print a picture of an ass.",
        },
        ["alter"]: {
            argsRequired: 2,
            permissionLevel: "admin",
            description: "Alter an image of cock and balls.",
        },
        ["ooc"]: {
            argsRequired: 1,
            permissionLevel: "default",
            description: "Send an OOC message. (Only Use for Important Game Breaking Issues)",
        },
    };

    function postToClient(event, data) {
        // Post to Script //
        console.log("Posting to client: " + `https://zro-dialog/${event}`)
        console.log(JSON.stringify(data))
        $.post(`https://zro-chat/${event}`, JSON.stringify(data));  
    }


    function ToggleUIVisibility(state) {
        var body = document.body;

        console.log(body.style.display);
        console.log(`New State: ${state}`);

        body.style.display = state ? "flex" : "none";

        if (state) { 
            Chat.ShowChat(true);

            if (document.activeElement != commandInput) {
                commandInput.value = ``;
                commandInput.focus();
                Chat.Suggestions.Load(` `);
                commandInput.value = ``;
                event.preventDefault();
            } else {
                console.log(document.activeElement);
                console.log("Active Element is the Command Input Element!");
                return;
            };
        } else {
            Chat.HideChat();
        };
    }

    DoesTargetHaveClassFromArray = function(target, classes) {
        console.log(`DoesTargetHaveClassFromArray?`)
        console.log(`Target: ${target}`);
        console.log(`Classes: ${classes}`);
        for (let checkClass = 0; checkClass < classes.length; checkClass++) {
            const curClass = classes[checkClass];
            if (target.classList.includes(curClass)) { 
                return true;
            };
        }
        // console.log(classes)
        console.log(`Target Doesn't Include a Class From List.`)
        return false;
    };

    Chat.IsVisible = false;

    Chat.ShowChat = function(shouldShowInput) {
        var chatContainer = document.getElementById("chat-container");
        chatContainer.style.display = `grid`;
        Chat.IsVisible = true;
        console.log(Chat.IsVisible)
        var inputContainer = document.getElementById("chat-input");
        if (!shouldShowInput) {
            inputContainer.style.display = `none`;
        } else {
            inputContainer.style.display = `flex`;
        };
    };

    Chat.HideChat = function() {
        var chatContainer = document.getElementById("chat-container");
        chatContainer.style.display = `none`;
        Chat.IsVisible = false;
        console.log(Chat.IsVisible);
        postToClient("toggleVisibility", {state: false});
    };

    Chat.LoadCommandList = function(list) {
        // Chat.Commands = list;
        console.log("New List:");
        console.log(JSON.stringify(list));

        // Commands \\
        Commands = {};

        for (let key = 0; key < list.length; key++) {
            const command = list[key];
            console.log("Command:")
            console.log(JSON.stringify(command));

            let suggestions = {};
            for (let index = 0; index < command.args.length; index++) {
                const arg = command.args[index];
                console.log(JSON.stringify(arg));
                suggestions[key] = {
                   description: arg.description || "No Description",
                   title: arg.label || "No Label",
                };
            };

            Commands[command.command] = {
                description: command.description,
                func: command.func || false,
                command: command.command,
                permissionLevel: command.permissionLevel,
                args: suggestions,
            }

            console.log(`Loaded New Command [${key}]:`)
            console.log(JSON.stringify(Commands[key]))
        }
    };



    Chat.Suggestions = {}

    Chat.Suggestions.Clear = function() { 
        let suggestionsContainer = document.querySelector('.chat-suggestions');
        
        // Clear previous suggestions
        suggestionsContainer.innerHTML = '';

        return true;
    };

    Chat.Suggestions.Load = function(text, noSuggestions) {
        // Empty array to store matching commands
        suggestions = [];
        if (noSuggestions) {
            // Get the chat-suggestions element from the DOM
            Chat.Suggestions.Clear();
        };

        if (text == ``) { 
            // Clear previous suggestions
            Chat.Suggestions.Clear();
            return
        }

        // Check if text starts with a command followed by a space
        const spaceIndex = text.indexOf(' ');
        const spaceCount = text.split(' ').length - 1;

        if (spaceIndex !== -1) {
            const command = text.substring(0, spaceIndex);
            const argsText = text.substring(spaceIndex + 1);
            if (Commands[command] && Commands[command].args) {
                let args = Commands[command].args;
                let argsList = {};
        
                let commandArgsString = ``;

                Object.values(args).forEach(function(arg, index) {
                    argsList[index] = {
                        title: arg.title,
                        description: arg.description
                    };
                    commandArgsString += ` [${arg.title}]`;
                });

                console.log(`Suggestion for Command:\n${command}"`);
                console.log(argsList);
                console.log(commandArgsString);
                
                suggestions.push({
                    command: `${command}`,
                    label: `${command}${commandArgsString}`,
                    argsList: argsList,
                    description: Commands[command].description,
                    args: Commands[command].args
                });
            }
        } else {
            // Loop through Commands object and find applicable commands
            for (let command in Commands) {
                if (command.startsWith(text)) {
                    let commandArgsString = ``;

                    for (const key in Commands[command].args) {
                        if (Commands[command].args.hasOwnProperty(key)) {
                          commandArgsString += ` [${Commands[command].args[key].title}]`;
                        }
                    };

                    console.log(`Suggestion for Command:\n${command}"`);
                    console.log(Commands[command].args);
                    console.log(commandArgsString);

                    suggestions.push({
                        command: `${command}`,
                        label: `${command}<div class='suggestion-args-text'>${commandArgsString}</div>`,
                        description: Commands[command].description,
                        args: Commands[command].args
                    });
                }
            }
        }
    
        // Get the chat-suggestions element from the DOM
        let suggestionsContainer = document.querySelector('.chat-suggestions');
    
        // Clear previous suggestions
        Chat.Suggestions.Clear();
    
        // Create and append HTML elements for each suggestion
        suggestions.forEach(function(suggestion) {
            let suggestionItem = document.createElement('div');
            suggestionItem.classList.add('chat-suggested-item');
    
            let commandElement = document.createElement('div');
            commandElement.classList.add('command');
    
            let commandText = document.createElement('div');
            commandText.classList.add('chat-suggested-item-text');
            console.log(suggestion)
            commandText.innerHTML = `<div class="command-text">/${suggestion.label || suggestion.command}</div>`;
            
            if (suggestion.argsList) {
                let title = ``;
                let description = ``;
                let argsArray = Object.values(suggestion.argsList);
                
                let index = 0;

                console.log("Current Space Index: " + spaceCount)

                let argsCount = Object.keys(argsArray).length;

                console.log(`${argsCount} <? ${spaceCount}`);

                if (argsCount < spaceCount) {
                    console.log(`more spaces then possible.`);
                    commandText.innerHTML = commandText.innerHTML;
                    commandInput.value = (commandInput.value).trim();
                    Chat.Suggestions.Load(commandInput.value);
                    return;
                }

                argsArray.forEach(function(arg) {
                    index++;
                    addClass = ``;
                    if (spaceCount == index) {
                        addClass = `arg-highlighted`;
                        description+= `
                            <div class="arg-description">${arg.description}</div>
                        `
                    };
                    
                    title += `
                        <div class="arg"> 
                            <div class="arg-option ${addClass}">[${arg.title}]</div>
                        </div>
                    `;


                });
                
                commandText.innerHTML = `<div class="command-text">/${suggestion.command} ${title}</div>${description}`
            };

            commandElement.appendChild(commandText);
            suggestionItem.appendChild(commandElement);

            if (!suggestion.argsList) {
                let descriptionElement = document.createElement('div');
                descriptionElement.classList.add('description-of-command');
                descriptionElement.textContent = suggestion.description;
                suggestionItem.appendChild(descriptionElement);
            };
    
            // Add click event handler to fill commandInput value and handle active argument
            suggestionItem.addEventListener('click', function() {
                // Assuming commandInput is the ID of your input element
                commandInput.value = suggestion.command;
                commandInput.focus();
                Chat.Suggestions.Load(suggestion.command)
            });
    
            suggestionsContainer.appendChild(suggestionItem);
        });
    };
    
    // Add click event handler to fill commandInput value and handle active argument
    clearChatButton.addEventListener('click', function() {
        // Get the messages element from the DOM
        let chatMessages = document.querySelector('.chat-messages');
        // Clear previous chat messages.
        chatMessages.innerHTML = '';
    });
    

    Chat.SendMessage = function(message, label) {
        if (!message) return;
        if (!label) { label = "System"; }

        // Handle Sending A Chat Message
        let chatMessages = document.querySelector('.chat-messages');
    
        // Create a new chat message element
        let chatMessageElement = document.createElement('div');
        chatMessageElement.classList.add('chat-message');
    
        // Create label element
        let labelElement = document.createElement('div');
        labelElement.classList.add('label');
        labelElement.textContent = label;
        chatMessageElement.appendChild(labelElement);
    
        // Create message element
        let messageElement = document.createElement('div');
        messageElement.classList.add('message');
        messageElement.textContent = message;
        chatMessageElement.appendChild(messageElement);
    
        // Add a class based on the lowercase label
        chatMessageElement.classList.add(`${label.toLowerCase()}-message`);
    
        // Append the new chat message element to the chat messages container
        chatMessages.appendChild(chatMessageElement);
    };

    Command.Execute = function(command, args) {
        command = command.toLowerCase();

        let numOfArgs = Object.keys(args).length;

        // Combines all args (words) after /ooc into one sentence.
        if (command == "ooc") { 
            let string = Object.values(args).join(' ');
            console.log("Command: OOC", "ARGS: " + string);
        };

        // Verify if the command exists or not, if not, it will not trigger.
        if (Chat && Chat.Commands && Chat.Commands.hasOwnProperty(command)) {
            let commandData = Chat.Commands[command]
            console.log("Command Data: ", commandData)
            if (!(numOfArgs >= commandData.argsRequired)) {
                Chat.SendMessage(`The number of arguments (${numOfArgs}) does not meet the amount required.`);
                return;
            };
        } else {
            // Handle the case where Chat.Commands[command] does not exist
        };

        // Handle Execution:
        postToClient("executeCommand", {command: command, args: args});

        // Lastly, close the chat box:
        ToggleUIVisibility(false);

        if (DebugMode) {
            console.log("Attempt to execute command with the following data:");
            console.log('Command:', command);
            console.log('Arguments:', JSON.stringify(args));
        };
    };

    commandInput.oninput = function(event) {
        var inputValue = event.target.value;
        var forbiddenCharacters = /[@#%^*/()":{}|<>]/g; // Add the characters you want to disable inside the brackets
    
        if (forbiddenCharacters.test(inputValue)) {
            event.target.value = inputValue.replace(forbiddenCharacters, '');
            return;
        };

        Chat.Suggestions.Load(inputValue);
    };

    commandInput.addEventListener('keydown', function(event) {
        if (event.key) {
            console.log(`Key Pressed: ${event.key}`)
        }

        // Escape is Pressed
        if (event.keyCode === 27) {
            // Close Chat Visual
            Chat.HideChat()
            event.preventDefault();
            return;
        }

        if (event.keyCode === 13) {
            // The Enter key was pressed
            // Add your Enter key handler code here
            var inputValue = event.target.value;

            // Split the input value into words
            var words = inputValue.split(' ');

            // Extract the command (first word)
            var command = words.shift();

            // The rest of the words are arguments
            var args = {};
            words.forEach(function(word, index) {
                args[index] = word;
            });

            commandInput.value = ``;

            Command.Execute(command, args);

            Chat.Suggestions.Load(` `, true)
        };

        if (event.key == "Tab") {
            // Tab Pressed
            console.log("Attempt Load Suggestion: ")
            console.log(suggestions[0])
            console.log(suggestions)
            if (commandInput.value != suggestions[0].command) {
                commandInput.value = `${suggestions[0].command}`;
                Chat.Suggestions.Load(suggestions[0].command);
            } else {
                // Handle Params
            }


            event.preventDefault();
        };
    });

    document.addEventListener('keydown', function(event) {
        if (event.key) {
            console.log(`Key Pressed: ${event.key}`);
        }

        if (event.keyCode === 84) {
            // T Key Pressed
            Chat.ShowChat(true);

            if (document.activeElement != commandInput) {
                commandInput.value = ``;
                commandInput.focus();
                Chat.Suggestions.Load(` `);
                commandInput.value = ``;
                event.preventDefault();
            } else {
                console.log(document.activeElement);
                console.log("Active Element is the Command Input Element!");
                return;
            };
        };

        if (event.key == "Tab") { 

        };
    });

    document.addEventListener("click", function(event) {
        console.log(event.target);

        // Thing to close chat if u click off
        // if (DoesTargetHaveClassFromArray(event.target, ["label", "message", "chat-message"])) {
        //     console.log(`active container is chat message container.`)
        //     return;
        // }

        if (document.activeElement != commandInput) { 
            Chat.HideChat();
            event.preventDefault();
            return;
        };
        return;
    });

    // setInterval(() => {
    //     if (Chat.IsVisible) {
    //         // Chat.HideChat();
    //     } else {
    //         Chat.ShowChat(true);
    //     };
    // }, 1500);

    window.addEventListener('message', (event) => {
        console.log(`UI Payload:`);
        console.log(JSON.stringify(event));
        if (event.data.action === 'toggleVisibility') {
            let newState = event.data.newState;
            ToggleUIVisibility(newState);
            console.log(newState);
        };

        if (event.data.action === "updateList") { 
            let commandList = event.data.commandList || {};
            Chat.LoadCommandList(commandList);
            console.log(event.data.action);
            console.log(JSON.stringify(event.data.commandList));
        };
    });
    

    DebugSendMessage = function(message, label) { 
        Chat.SendMessage(message, label);
    };

    
    DebugListCommands = function() {
        console.log(JSON.stringify(Commands));
    }

    DebugListCommands();
};
