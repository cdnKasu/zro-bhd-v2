import { fetchNui } from "./fetchNui.js";
import { createOptions } from "./createOptions.js";

const optionsWrapper = document.getElementById("options-wrapper");
const body = document.body;
const eye = document.getElementById("eyeSvg");
let currentHighlightedOption = 0; // Initialize the currently highlighted option index

let iconOpt = {
  ["grab"]: "fas fa-hand-back-fist",
  ["pointer"]: "fas fa-hand-pointer",
  ["talk"]: "fas fa-comment",
}


window.addEventListener("message", (event) => {
  optionsWrapper.innerHTML = "";

  switch (event.data.event) {
    case "visible": {
      body.style.visibility = event.data.state ? "visible" : "hidden";

      if (!event.data.state) {
        currentHighlightedOption = 0;
        eye.innerHTML = `<i class="fas fa-hand"></i>`
      }

      return eye.classList.remove("eye-hover");
    }

    case "leftTarget": {
      eye.innerHTML = `<i class="fas fa-hand"></i>`
      return eye.classList.remove("eye-hover");
    }

    case "setTarget": {
      eye.classList.add("eye-hover");

      let interactType = "grab";

      if (event.data.options) {
        console.log(JSON.stringify(event.data.options))
        for (const type in event.data.options) {
          event.data.options[type].forEach((data, id) => {
            if (id == 0) {
              if (data.interactType) { 
                interactType = data.interactType;
              };
            }
            createOptions(type, data, id + 1);
          });
        }
      }

      if (event.data.zones) {
        for (let i = 0; i < event.data.zones.length; i++) {
          event.data.zones[i].forEach((data, id) => {
            if (id == 0) {
              if (data.interactType) { 
                interactType = data.interactType;
              };
            }
            createOptions("zones", data, id + 1, i + 1);
          });
        }
      }

      // Change Middle Icon If Applicable //
      eye.innerHTML = `<i class="${iconOpt[interactType] || "fas fa-hand"}"></i>`

      // Calculate the new highlighted option based on the scroll direction
      // currentHighlightedOption = 0;

      // Ensure the highlighted option is within the valid range
      currentHighlightedOption = Math.max(0, Math.min(currentHighlightedOption, optionsWrapper.children.length - 1));

      // Remove the 'option-highlighted' class from all options
      Array.from(optionsWrapper.children).forEach((option) => {
        option.classList.remove("option-highlighted");
      });

      // Add the 'option-highlighted' class to the currently highlighted option
      optionsWrapper.children[currentHighlightedOption].classList.add("option-highlighted");
    }
  }
});

window.addEventListener("wheel", (event) => {
  // Calculate the new highlighted option based on the scroll direction
  currentHighlightedOption += event.deltaY < 0 ? -1 : 1;

  // Ensure the highlighted option is within the valid range
  currentHighlightedOption = Math.max(0, Math.min(currentHighlightedOption, optionsWrapper.children.length - 1));

  // Remove the 'option-highlighted' class from all options
  Array.from(optionsWrapper.children).forEach((option) => {
    option.classList.remove("option-highlighted");
  });

  // Add the 'option-highlighted' class to the currently highlighted option
  optionsWrapper.children[currentHighlightedOption].classList.add("option-highlighted");
});

function SelectedHighlightedOption() {
  const highlightedOption = optionsWrapper.children[currentHighlightedOption];
    
  // Check if the highlighted option has the class 'option-highlighted'
  if (highlightedOption.classList.contains("option-highlighted")) {
    console.log("[Debug] Target Data: ", JSON.stringify(highlightedOption));

    // when nuifocus is disabled after a click, the hover event is never released
    highlightedOption.style.pointerEvents = "none";
    // Call the onClick function
    fetchNui("select", [highlightedOption.targetType, highlightedOption.targetId, highlightedOption.zoneId]);
    // is there a better way to handle this? probably
    setTimeout(() => (highlightedOption.style.pointerEvents = "auto"), 100);
  }
}

// Select Option Listener:

function selectHandler(event) {
  if (event.key === 'e' || event.key === 'E' || event.button === 0) {
    SelectedHighlightedOption()
  };
}

document.addEventListener('keydown', selectHandler);
document.addEventListener('click', selectHandler);