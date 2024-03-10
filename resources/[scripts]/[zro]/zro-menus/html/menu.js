const ContainerElement = document.getElementById("container");
let MenuActive = false;
let buttonParams = [];
let lastButtonIsTitle = false;

const openMenu = (data = null) => {
    let html = "";

    ContainerElement.style.backgroundColor = "rgba(23, 24, 26, 0.85)";

    data.forEach((item, index) => {
        if(!item.hidden) {
            let header = item.header;
            let message = item.txt || item.text;
            let isMenuHeader = item.isMenuHeader;
            let isDisabled = item.disabled;
            let icon = item.icon;
            html += getButtonRender(header, message, index, isMenuHeader, isDisabled, icon, data.length);
            if (item.params) buttonParams[index] = item.params;
        }
    });

    $("#buttons").html(html);

    $('.button').click(function() {
        const target = $(this)
        if (!target.hasClass('title') && !target.hasClass('disabled')) {
            postData(target.attr('id'));
        }
    });

    MenuActive = true;
};

const getButtonRender = (header, message = null, id, isMenuHeader, isDisabled, icon, numOfButtons) => {
    let styles = ""
    if (icon) { iconhtml = `<div class="icon"><i class="${icon}" onerror="this.onerror=null; this.remove();"></i></div>`} else {iconhtml = ``};

    if (numOfButtons == id + 1) {
        if (!lastButtonIsTitle) {
            styles = "last-button";
        } else {
            styles = "";
        }
    } else {
        if (!lastButtonIsTitle) {
            styles = "middle-button";
        };
    }

    if (isMenuHeader) { lastButtonIsTitle = true; } else { lastButtonIsTitle = false; };
    
    return `
        <div class="${isMenuHeader ? "title" : `button ${styles}`} ${isDisabled ? "disabled" : ""}" id="${id}">
            <div class="top-section">
                ${iconhtml}
                <div class="header"> ${header}</div>
            </div>    
            <div class="column">
                ${message ? `<div class="text">${message}</div>` : ""}
            </div>
        </div>
    `;
};

const closeMenu = () => {
    $("#buttons").html(" ");
    ContainerElement.style.backgroundColor = "transparent";
    buttonParams = [];
    MenuActive = false;
};

const postData = (id) => {
    $.post(`https://${GetParentResourceName()}/clickedButton`, JSON.stringify(parseInt(id) + 1));
    return closeMenu();
};

const cancelMenu = () => {
    $.post(`https://${GetParentResourceName()}/closeMenu`);
    return closeMenu();
};



window.addEventListener("message", (event) => {
    const data = event.data;
    const buttons = data.data;
    const action = data.action;
    switch (action) {
        case "OPEN_MENU":
        case "SHOW_HEADER":
            return openMenu(buttons);
        case "CLOSE_MENU":
            return closeMenu();
        default:
            return;
    }
});