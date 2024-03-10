const DebugMode = {
    fishing: {
        prints: false,
        autoStart: false,
    }
}

function toggleVisibility(elemClass) {
    const element = document.querySelector(elemClass);
    if (element) {
        element.classList.toggle('visible');
    }
}

function ToggleGameContainer() {
    toggleVisibility('.game-container');
}