const Targeting = Vue.createApp({
    data() {
        return {
            Show: false,
            ChangeTextIconColor: false, // This is if you want to change the color of the icon next to the option text with the text color
            StandardEyeIcon: 'img:./img/circle.png', // Instead of icon it's using a image source found in HTML 
            CurrentIcon: 'img:./img/circle.png', // Instead of icon it's using a image source found in HTML
            SuccessIcon: 'img:./img/hand_highlighted_upscaled.png', // Instead of icon it's using a image source found in HTML
            SuccessColor: "white",
            StandardColor: "white",
            TargetHTML: "",
            TargetEyeStyleObject: {
                color: "white", // This is the standardcolor, change this to the same as the StandardColor if you have changed it
            },
        }
    },
    destroyed() {
        window.removeEventListener("message", this.messageListener);
        window.removeEventListener("mousedown", this.mouseListener);
        window.removeEventListener("keydown", this.keyListener);
        window.removeEventListener("mouseover", this.mouseOverListener);
        window.removeEventListener("mouseout", this.mouseOutListener);
    },
    mounted() {
        this.targetLabel = document.getElementById("target-label");
        this.interactionLabel = document.getElementById("interaction-label");
        this.messageListener = window.addEventListener("message", (event) => {
            switch (event.data.response) {
                case "openTarget":
                    this.OpenTarget();
                    break;
                case "closeTarget":
                    this.CloseTarget();
                    break;
                case "foundTarget":
                    this.FoundTarget(event.data.interactionLabel, event.data.targeticon);
                    break;
                case "validTarget":
                    this.ValidTarget(event.data);
                    break;
                case "leftTarget":
                    this.LeftTarget();
                    break;
            }
        });

        this.mouseListener = window.addEventListener("mousedown", (event) => {
            let element = event.target;
            if (element.id) {
                const split = element.id.split("-");
                if (split[0] === "target" && split[1] !== "eye" && event.button == 0) {
                    fetch(`https://${GetParentResourceName()}/selectTarget`, {
                        method: "POST",
                        headers: { "Content-Type": "application/json; charset=UTF-8" },
                        body: JSON.stringify(split[2])
                    }).then(resp => resp.json()).then(_ => {});
                    this.targetLabel.innerHTML = "";
                    this.interactionLabel.innerHTML = "";
                    this.interactionLabel.style.display = "none";
                    this.Show = false;
                }
            }

            if (event.button == 2) {
                this.LeftTarget();
                fetch(`https://${GetParentResourceName()}/leftTarget`, {
                    method: "POST",
                    headers: { "Content-Type": "application/json; charset=UTF-8" },
                    body: ""
                }).then(resp => resp.json()).then(_ => {});
            }
        });

        this.keyListener = window.addEventListener("keydown", (event) => {
            if (event.key == "Escape" || event.key == "Backspace") {
                this.CloseTarget();
                fetch(`https://${GetParentResourceName()}/closeTarget`, {
                    method: "POST",
                    headers: { "Content-Type": "application/json; charset=UTF-8" },
                    body: ""
                }).then(resp => resp.json()).then(_ => {});
            }
        });

        this.mouseOverListener = window.addEventListener("mouseover", (event) => {
            const element = event.target;
            if (element.id) {
                const split = element.id.split("-");
                if (split[0] === "target" && split[1] === "option") {
                    event.target.style.color = this.SuccessColor;
                    if (this.ChangeTextIconColor) document.getElementById(`target-icon-${index}`).style.color = this.SuccessColor;
                }
            }
        });

        this.mouseOutListener = window.addEventListener("mouseout", (event) => {
            const element = event.target;
            if (element.id) {
                const split = element.id.split("-");
                if (split[0] === "target" && split[1] === "option") {
                    element.style.color = this.StandardColor;
                    if (this.ChangeTextIconColor) document.getElementById(`target-icon-${index}`).style.color = this.StandardColor;
                }
            }
        });
    },
    methods: {
        OpenTarget() {
            this.targetLabel.innerHTML = "";
            this.interactionLabel.innerHTML = "";
            this.interactionLabel.style.display = "none";
            this.Show = true;
            this.TargetEyeStyleObject.color = this.StandardColor;
        },

        CloseTarget() {
            this.targetLabel.innerHTML = "";
            this.interactionLabel.innerHTML = "";
            this.interactionLabel.style.display = "none";
            this.TargetEyeStyleObject.color = this.StandardColor;
            this.Show = false;
            this.CurrentIcon = this.StandardEyeIcon;
        },

        FoundTarget(interactionLabel, targeticon) {

            // if (!item.data) { return };

            // console.log(JSON.stringify(item));

            if (targeticon != null) {
                this.CurrentIcon = targeticon
            } else {
                this.CurrentIcon = this.SuccessIcon;
            };
            
            if (interactionLabel != null) { 
                this.interactionLabel.innerHTML = `${interactionLabel}`
                this.interactionLabel.style.display = "flex"
            } else {
                this.interactionLabel.innerHTML = `Interaction`
                this.interactionLabel.style.display = "flex"
            };

            this.TargetEyeStyleObject.color = this.SuccessColor;
        },

        ValidTarget(item) {
            this.targetLabel.innerHTML = "";
            this.interactionLabel.innerHTML = "";
            this.interactionLabel.style.display = "none";
            for (let [index, itemData] of Object.entries(item.data)) {
                if (itemData !== null) {
                    index = Number(index) + 1;

                    if (this.ChangeTextIconColor) {
                        this.interactionLabel.innerHTML = `${itemData.interactionLabel} `;
                        
                        this.targetLabel.innerHTML +=
                        `<div class="option" id="target-option-${index}" style="margin-bottom: 0vh; color: ${this.StandardColor}">
                            <span id="target-icon-${index}" style="color: ${this.StandardColor}">
                                <i class="${itemData.icon}"></i>
                            </span>
                            ${itemData.label}
                        </div>`;
                    } else {
                        this.interactionLabel.innerHTML = `${itemData.interactionLabel} `;

                        this.targetLabel.innerHTML +=
                        `<div class="option" id="target-option-${index}" style="margin-bottom: 0vh; color: ${this.StandardColor}">
                            <span id="target-icon-${index}" style="color: ${this.SuccessColor}">
                                <i class="${itemData.icon}"></i>
                            </span>
                            ${itemData.label}
                        </div>`;
                    };
                    this.interactionLabel.style.display = "flex";
                }
            }
        },

        LeftTarget() {
            this.targetLabel.innerHTML = "";
            this.interactionLabel.innerHTML = "";
            this.interactionLabel.style.display = "none";
            this.CurrentIcon = this.StandardEyeIcon;
            this.TargetEyeStyleObject.color = this.StandardColor;
        }
    }
});

Targeting.use(Quasar, { config: {} });
Targeting.mount("#target-wrapper");