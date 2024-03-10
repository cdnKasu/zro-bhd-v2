const body = document.body;
const developerInfo = "Press 'U' to Focus UI - Press 'H' to Hide";
let sampleData = {     
    header: "Weapons Testing",
    listed: {
        [0] : {label: "Material Hit", content : "-5125522"},
        [1] : {label: "Weapon Hash", content : "WEAPON_PISTOL"},
        [2] : {label: "Weapon Type", content : "Pistol", copy: true},
        [3] : {label: "Distance Fired", content : "84.5M"},
        [4] : {label: "Impact Coordinate", content : "vector3(242.0, 2428.0, 42.2)", copy : true},
    },
    footer: "Resource: zro-weapons_testing"
};

function InterpretData(jsonData) {
    // Get the existing container or create a new one if not exists
    let container = document.querySelector('.listed-container');

    if (!container) {
        container = document.createElement('div');
        container.classList.add('listed-container');
    } else {
        // Clear existing content
        container.innerHTML = '';
    }

    // Add header
    const header = document.createElement('div');
    header.classList.add('header');
    header.textContent = jsonData.header;
    container.appendChild(header);

    // Add listed content
    const listedContent = document.createElement('div');
    listedContent.classList.add('listed-content');

    for (const key in jsonData.listed) {
        const item = jsonData.listed[key];

        // Create content item div
        const contentItem = document.createElement('div');
        contentItem.classList.add('listed-content-item');

        // Add label and content
        contentItem.textContent = `${item.label}: ${item.content}`;

        // Check if it needs to be copyable
        if (item.copy) {
            contentItem.classList.add('copyable');

            // Create copy button
            const copyBtn = document.createElement('button');
            copyBtn.type = 'button';
            copyBtn.classList.add('copy-btn');
            copyBtn.setAttribute('aria-hidden', 'true');
            copyBtn.setAttribute('aria-label', 'Copy to clipboard');
            contentItem.addEventListener('click', () => copyToClipboard(item.content));
            copyBtn.addEventListener('click', () => copyToClipboard(item.content));

            // Create visually hidden span with copy icon
            const visuallyHiddenSpan = document.createElement('span');
            visuallyHiddenSpan.classList.add('visually-hidden');
            visuallyHiddenSpan.innerHTML = '<i class="fas fa-copy"></i>';

            // Append visually hidden span to button
            copyBtn.appendChild(visuallyHiddenSpan);

            // Append copy button to content item
            contentItem.appendChild(copyBtn);
        }

        // Append content item to listed content
        listedContent.appendChild(contentItem);
    }

    // Append listed content to main container
    container.appendChild(listedContent);

    // Add footer
    const footer = document.createElement('div');
    footer.classList.add('footer');
    footer.textContent = jsonData.footer;
    container.appendChild(footer);

    // Add footer2
    const InformationPanel = document.createElement('div');
    InformationPanel.classList.add('dev-info-panel');
    InformationPanel.textContent = developerInfo;
    container.appendChild(InformationPanel);

    // Append the generated structure to the body or any other container
    document.body.appendChild(container);
}

function copyToClipboard(text) {
    const textarea = document.createElement('textarea');
    textarea.value = text;
    document.body.appendChild(textarea);
    textarea.select();
    document.execCommand('copy');
    document.body.removeChild(textarea);
}

// Example usage
InterpretData(sampleData);

window.addEventListener("message", (event) => {

});

