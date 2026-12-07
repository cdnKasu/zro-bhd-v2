<template>
  <div id="app">
    <!-- Character Selection Container -->
    <div class="character-selection-container" id="character-selection-container" @mouseenter="resetCamera()">
      <header class="header">
        <span class="title">Character Selection</span>
        <span class="description">Choose A Character To Play</span>
        <div class="underlines">
          <div class="underline-back"></div>
          <div class="underline"></div>
          <div class="underline-box"></div>
        </div>
      </header>

      <main class="main-content" @mouseenter="resetCamera()">
        <!-- Main Content Placeholder -->
      </main>

      <div class="character-boxes">
        <div
          v-for="(character, index) in globalStore.characters"
          :key="index"
          class="character-box"
          @click="selectCharacter(character.citizenid)"
          @mouseenter="hoveredCharacter(character.citizenid)"
        >
          <div class="box-content">
            <!-- <div class="character-icon">
              <img class="character-image" src="" />
            </div> -->
            <div class="character-information">
              <p class="character-name">{{ character.firstName || "First" }} {{ character.lastName || "Last" }}</p>
              <p class="character-data"><div class="key">SID:</div>{{ character.citizenid || "====" }}</p>
              <p class="character-data"><div class="key">Phone:</div>{{ character.phone || "123-456-7890"}}</p>
              <p class="character-data"><div class="key">Bank:</div>{{ character.bank || "BOA-215218" }}</p>
            </div>
            <div class="delete-character-icon">
              <div class="delete-char-button" @click.stop="triggerDeleteConfirmation(character.citizenid)">
                Delete
              </div>
            </div>
          </div>
        </div>

        <!-- Add Character Box -->
        <div
          class="character-box add-character-box"
          @click="showModal = true"
          @mouseenter="resetCamera()"
        >
          <div class="box-add-character">
            <p>+</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Popup Dialog -->
    <div v-if="showModal" class="modal">
      <div class="modal-content">
        <h2>Create New Character</h2>
        <form @submit.prevent="createCharacter">
          <div class="form-group">
            <label for="firstName">First Name:</label>
            <input v-model="newCharacter.firstName" type="text" id="firstName" placeholder="First Name" required />
          </div>
          <div class="form-group">
            <label for="lastName">Last Name:</label>
            <input v-model="newCharacter.lastName" type="text" id="lastName" placeholder="Last Name" required />
          </div>
          <div class="form-group">
            <label for="birthdate">Date of Birth:</label>
            <input
              v-model="newCharacter.birthdate"
              type="date" class="native-date-input"
              :max="maxBirthdate"
              :min="minBirthdate"
              placeholder="Select Date of Birth"
              required
            />
          </div>
          <div class="form-group">
            <label for="nationality">Nationality:</label>
            <select v-model="newCharacter.nationality" class="custom-select" placeholder="Nationality">
              <option value="" disabled>Select a Nationality</option>
              <option v-for="nationality in countries" :key="nationality" :value="nationality">
                {{ nationality }}
              </option>
            </select>
          </div>
          <div class="form-group">
            <label for="bodyType">Body Type:</label>
            <select v-model="newCharacter.bodyType" id="bodyType" class="custom-select" placeholder="Body Type">
              <option value="0">Masculine</option>
              <option value="1">Feminine</option>
            </select>
          </div>
          <div class="form-group">
            <label for="pronouns">Pronouns:</label>
            <select v-model="newCharacter.pronouns" id="pronouns" class="custom-select" placeholder="Pronouns">
              <option value="He/Him">He/Him</option>
              <option value="She/Her">She/Her</option>
              <option value="They/Them">They/Them</option>
              <option value="Other">Other</option>
            </select>
          </div>
          <div class="buttons">
            <button type="button" @click="cancelModal">Cancel</button>
            <button type="submit">Create Character</button>
          </div>
        </form>
      </div>
    </div>

     <!-- Confirmation Modal -->
    <div v-if="showConfirmationModal" class="modal">
      <div class="confirm-modal-content">
        <div class="confirm-title">{{ confirmationMessage }}</div>
        <div class="confirm-buttons">
          <button type="button" @click="handleConfirmation(false)">Cancel</button>
          <button type="button" @click="handleConfirmation(true)">I'm Sure</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted} from "vue";
import { useGlobalStore } from "../stores/global";
import api from "../api/axios";
import { type } from "os";

const today = new Date();
const maxBirthdate = new Date(
  today.getFullYear() - 18,
  today.getMonth(),
  today.getDate()
).toISOString().split("T")[0];

const minBirthdate = new Date(
  today.getFullYear() - 100,
  today.getMonth(),
  today.getDate()
).toISOString().split("T")[0];

// Modal Visibility
const showModal = ref(false);

const countries = ref([
  "United States", "Canada", "United Kingdom", "Australia", "Germany", "France", "India", "China", "Japan", "Brazil", "Mexico", "Italy", "South Korea", "Russia", "South Africa", "Nigeria", "Argentina", "Netherlands", "Spain", "Sweden", "Switzerland", "Turkey", "Saudi Arabia", "New Zealand", "Norway", "Singapore", "Israel"
]);

// New Character Form Data
const newCharacter = ref({
  firstName: "",
  lastName: "",
  birthdate: "",
  nationality: "",
  bodyType: "",
  pronouns: "",
});

// let maxCharacters = 4;

interface Character {
  citizenid: string;
  cid: number;
  firstName: string;
  lastName: string;
  picture: string;
  charinfo: string;
  last_updated: string;
}

let characters: Character[] = []
// [
//   {
//     citizenid: '1001',
//     cid: 1,
//     firstName: 'Bartholomew',
//     lastName: 'Thompson',
//     charinfo:
//       '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
//     last_updated: '2024-07-24 21:08:40',
//   },
//   {
//     citizenid: '1002',
//     cid: 2,
//     firstName: 'Michael',
//     lastName: 'Ina',
//     charinfo:
//       '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
//     last_updated: '2024-07-24 21:08:40',
//   },
//   {
//     citizenid: '1003',
//     cid: 3,
//     firstName: 'James',
//     lastName: 'Murphyth',
//     charinfo:
//       '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
//     last_updated: '2024-07-24 21:08:40',
//   },
//   {
//     citizenid: '1004',
//     cid: 4,
//     firstName: 'Boom',
//     lastName: 'Boppitybopbopboompowington',
//     charinfo:
//       '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
//     last_updated: '2024-07-24 21:08:40',
//   },
//   // Default Data / Structure
// ]

const globalStore = useGlobalStore();

const selectCharacter = async (cid) => {
  try {
    await api.post("selectCharacter", cid);
  } catch (error) {
    await api.post("error", error.message);
  }
}

// Refs for the modal
const showConfirmationModal = ref(false);
const confirmationMessage = ref("");
const confirmationCallback = ref<(() => void) | null>(null);

// Function to show the confirmation modal with a custom message and callback
const showConfirmation = (message: string, callback: () => void) => {
  confirmationMessage.value = message;
  confirmationCallback.value = callback;
  showConfirmationModal.value = true;
};

// Function to handle the confirmation (Yes or No)
const handleConfirmation = (confirmed: boolean) => {
  if (confirmed && confirmationCallback.value) {
    confirmationCallback.value(); // Execute the callback if confirmed
  }
  showConfirmationModal.value = false; // Close the modal
};

const resetNewCharInput = () => {
  newCharacter.value = {
    firstName: "",
    lastName: "",
    birthdate: "",
    nationality: "",
    bodyType: "0", // Resetting bodyType to default male option
    pronouns: "",
  };
};

// Function to close modal and reset form
const cancelModal = () => {
  showModal.value = false;
  resetNewCharInput();
  console.log("modal cancelled!")
};

const firstNameMaxLength = 16;
const lastNameMaxLength = 16;
// Regular expression to allow only alphabetic characters and spaces
const nameRegex = /^[a-zA-Z\s]+$/;

function validateCharacterData(data) {
  const charData = data.value

  console.log(charData.firstName)

  // Make Sure No Data Is Missing:
  if (!charData.firstName) { 
    return "Missing First Name"
  };

  if (!charData.lastName) { 
    return "Missing Last Name"
  };
  
  if (!charData.birthdate) {
    return "Missing Birthdate" 
  };

  if (!charData.nationality) { 
    return "Missing Nationality"
  };

  if (!charData.bodyType) { 
    return "Missing Body Type"
  };

  if (!charData.pronouns) { 
    return "Missing Pronouns"
  };

  if (!nameRegex.test(charData.firstName)) { 
    return "Disallowed Characters in First Name"
  };

  if (charData.firstName.length > firstNameMaxLength) { 
    return "First Name Too Long"
  };
  
  if (!nameRegex.test(charData.lastName)) { 
    return "Disallowed Characters in Last Name"
  };

  if (charData.lastName.length > lastNameMaxLength) { 
    return "Last Name Too Long"
  };

  return true;
}

// Add Character Function
const createCharacter = async () => {

  console.log("Creating New Character!");
  console.log(JSON.stringify(newCharacter))

  const validated = validateCharacterData(newCharacter);

  if (typeof(validated) == "string") { 
    alert(validated);
    return;
  };

  const newChar = {
    cid: characters.length + 1,
    firstName: newCharacter.value.firstName,
    lastName: newCharacter.value.lastName,
    bodyType: newCharacter.value.bodyType,
    pronouns: newCharacter.value.pronouns,
    birthdate: newCharacter.value.birthdate,
    nationality: newCharacter.value.nationality,
    last_updated: new Date().toISOString(),
  };

  try {
    cancelModal();
    await api.post("createNewCharacter", newChar);
  } catch (error) {
    await api.post("error", error.message);
  }
};

const deleteCharacter = async (cid) => {
  try {
    await api.post("deleteCharacter", cid);
  } catch (error) {
    await api.post("error", error.message);
  }
};

// Example: Triggering the modal with a dynamic action
const triggerDeleteConfirmation = (cid: string) => {
  showConfirmation("Are you sure you want to delete this character?", () => deleteCharacter(cid));
};

const hoveredCharacter = async (cid) => {
  try {
    await api.post("hoveredCharacter", typeof(cid) == "string" && cid || "new");
  } catch (error) {
    await api.post("error", error.message);
  }
}

const resetCamera = async () => {
  try {
    await api.post("resetCamera");
  } catch (error) {
    await api.post("error", error.message);
  }
}

const exitMenu = async () => {
  try {
    await api.post("exitMenu");
  } catch (error: any) {
    await api.post("error", error.message);
  }
};

onMounted(() => {
  // Show Select
  const charSelectContainer = document.getElementById("character-selection-container");
  if (charSelectContainer) { 
    charSelectContainer.style.background = "transparent";
  }
});

</script>

<style>


/* Global Variables */
:root {
  --bg-gradient: linear-gradient(159deg, rgba(23,28,24,1) 0%, rgba(8,45,64,1) 35%, rgba(6,56,56,1) 79%, rgba(17,51,31,.85) 100%);
  --bg-gradient-tsp: linear-gradient(159deg, rgba(23,28,24,.85) 0%, rgba(8,45,64,.85) 35%, rgba(6,56,56,.85) 79%, rgba(17,51,31,.85) 100%);
  --gradient-top-down: linear-gradient(180deg,
   rgba(8,45,64,0.45),rgba(6,56,56,.55), rgba(8,45,64,0.55), rgba(26, 40, 53, 0.55), rgba(8,45,64,0.45), transparent
  );
  --gradient-down-top: linear-gradient(0deg,
  rgba(8,45,64,0.45),rgba(6,56,56,.55), rgba(8,45,64,0.55), rgba(26, 40, 53, 0.45), rgba(8,45,64,0.35), transparent
 );
  --main-bg-color: #2c3e5025;
  --selection-bg: #f5f5f5;
  --box-bg: #5cb0c57a;
  --box-bg-solid: #5cb0c5;
  --box-add-border-color: #5ce17fbd;
  --box-border-color: #42c2e285;
  --box-shadow-color: #42c2e2f3;
  --text-color: #ffffff;
  --text-color-grey: #c7c7c7;
  --header-font: 'Mohave', sans-serif;
  --box-width: 250pt;
  --box-height: 110pt;
  --box-border-radius: 10px;
  --padding: 1rem;
}

body {
  margin: 0;
  font-family: var(--header-font);
  color: var(--text-color);
  user-select: none !important;
}

#app {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100vh;
  width: 100vw;
  box-sizing: border-box;
  box-shadow: 0 0 15px var(--app-shadow);
  border-radius: 1rem;
}

.character-selection-container {
  width: 100%;
  height: 100%;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  overflow: hidden;
  background: black;
  transition: background 1s ease-out;
}

.header {
  padding: 2rem;
  text-align: center;
  font-size: 1.25rem;
  font-family: var(--header-font);
  margin-bottom: 20px;
  background: var(--gradient-top-down);
  box-sizing: border-box;
  display: flex;
  justify-content: center;
  align-items: center;
  flex-direction: column;
  gap: 0rem;
}

.header .title { 
  font-weight: 600;
  font-size: 2rem;
  color: white;
}

.header .description { 
  color: var(--text-color-grey);
}

.underlines { 
  display: flex;
  justify-content: center;
  align-items: center;
  margin: 1rem;
}

.underlines * {
  position: absolute;
  margin: 0.5rem;
}

.underline-back {
  width: 100%;
  height: 4px;
  background: linear-gradient(45deg,transparent,transparent,#4747474a,#4747474a,transparent,transparent);
}

.underline { 
  width: 35%;
  height: 4px;
  background: linear-gradient(45deg,transparent,transparent,#49d5ff7c,#49d5ff7c,transparent,transparent);
}

.underline-box { 
  height: 1.4%;
  aspect-ratio: 1/1;
  background: var(--box-bg-solid);
  transform: rotate(-45deg);
  border-radius: 0.2rem;
}

.main-content {
  flex: 1;
  display: flex;
  justify-content: center;
  align-items: center;
}

.character-boxes {
  display: flex;
  align-items: center;
  gap: 4rem;
  padding: 3rem;
  background: var(--gradient-down-top);
}

.character-box {
  position: relative;
  overflow: hidden;
  width: var(--box-width);
  /* height: var(--box-height); */
  background: var(--bg-gradient-tsp);
  border-radius: var(--box-border-radius);
  display: flex;
  justify-content: center;
  align-items: center;
  cursor: pointer;
  transition: transform .3s ease,box-shadow .3s ease;
  flex-direction: column;
  border: 2px solid var(--box-border-color);
}

.character-box:hover {
  transform: scale(1.05);
  border: 2px solid var(--box-bg);
}

.character-box.add-character-box {
  background-color: var(--box-bg); /* Lighter color for add button */
  width: calc(var(--box-width) / 4);
  height: calc(var(--box-height) / 2);
}

.add-character-box { 
  color: white;
  display: flex;
  width: 100%;
  height: 100%;
  font-size: 2rem;
}

.character-box.add-character-box:hover {
  transform: scale(1.05);
  border: 2px solid var(--box-bg);
}

.box-header { 
  color: #fff;
  font-weight: 500;
  font-size: 1.1rem;
  display: flex;
  flex-direction: row;
  justify-content: flex-end;
  align-items: center;
  position: fixed;
  transform: translate(112.5pt, -50pt) rotate(45deg);
  background: transparent;
  padding: 0.4rem;
  border-radius: var(--box-border-radius);

}

.box-header i {
  transform: rotate(-45deg);
}

.character-image {
  width: 15px;
  opacity: 1;
  aspect-ratio: 1/1;
  width: 6rem;
  border-radius: 10px;
  border: 2px solid transparent;
}

.character-icon {
  height: 6rem;
  aspect-ratio: 1/1;
  border: 2px solid var(--box-border-color);
  background-color: var(--box-bg);
  border-radius: var(--box-border-radius);
  justify-content: center;
  align-items: center;
  display: flex;
}

.delete-character-icon { 
  display: flex;
  height: 100%;
  width: 100%;
  border-radius: 0.6rem;
  justify-content: flex-end;
  padding: 0.6rem;
}

.delete-char-button { 
  height: fit-content;
  background: rgba(0, 0, 0, 0.40);
  padding: 0.85rem;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 0.6rem;
}

.delete-char-button:hover { 
  filter: brightness(0.8);
}

.trash-icon { 
  height: 2rem;
}

.character-information {
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: flex-start;
  gap: 0.1rem;
  color: var(--box-bg);
  font-size: 1.2rem;
  width: 100%;
}

.box-content {
  display: flex;
  height: 100%;
  width: 100%;
  justify-content: center;
  align-items: center;
  flex-direction: revert;
  gap: 1.1rem;
  padding: 1rem;
}

.character-box:hover:not(.add-character-box) {
  filter: brightness(0.9);
}

.box-content p {
  margin: 0;
  font-size: 1rem;
}

.character-name {
  font-weight: bold;
  font-size: 1.2rem;
  color: white;
}

.character-data {
  display: flex;
  flex-direction: row;
  gap: 0.1rem;
  font-size: 1.05rem;
  margin-top: 5px;
  color: var(--text-color-grey);
  text-overflow: ellipsis;
  overflow: hidden;
}

.character-data .key { 
  font-weight: bold;
  color: white;
}

.add-character-box .box-content p {
  font-size: 2rem;
  margin: 0;
  font-weight: bold;
}

/* Add your modal and form styles here */
.modal {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  justify-content: center;
  align-items: center;
}

.modal-content {
  padding: 2rem;
  border-radius: 10px;
  width: 400px;
  box-shadow: 0 2px 10px #0000001a;
  background: var(--bg-gradient-tsp);  
  color: white;
}

.modal-content h2 { 
  display: flex;
  justify-content: center;
  align-items: center;
  margin-bottom: 2rem;
}

.form-group {
  margin-bottom: 1rem;
}

.form-group label {
  display: block;
  font-weight: bold;
  margin-bottom: 0.5rem;
}

.form-group input,
.form-group select {
  width: 100%;
  padding: 0.5rem;
  border: 2px solid #ccc;
  border-radius: 5px;
  color: white;
  background-color: rgba(0, 0, 0, 0.25);
}

.form-group input:focus,
.form-group select:focus { 
  outline: none;
  border-color: var(--box-bg);
}

.buttons {  
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.4rem;
  margin-top: 2rem;
}

.confirm-modal-content {
  padding: 1rem;
  border-radius: 10px;
  width: 400px;
  box-shadow: 0 2px 10px #0000001a;
  background: var(--bg-gradient-tsp);
  color: #fff;
  display: flex;
  justify-content: center;
  align-items: center;
  flex-direction: column;
  gap: 0.5rem;
}

.confirm-title { 
  display: flex;
  justify-content: center;
  align-items: center;
  font-size: 1.2rem;

}

.confirm-buttons {  
  display: flex;
  align-items: flex-end;
  gap: 0.4rem;
}


button {
  padding: 0.5rem;
  border: 2px solid #ccc;
  border-radius: 5px;
  color: white;
  background-color: rgba(0, 0, 0, 0.25);
}

button:hover { 
  border: 2px solid var(--box-bg);
  cursor: pointer;
}

/* Calendar Styling */
.styled-date-picker {
  position: relative;
  font-family: var(--header-font);
}

.native-date-input {
  -webkit-appearance: none; /* Removes native styling in Chrome/Safari */
  -moz-appearance: textfield; /* Removes spinner arrows in Firefox */
  appearance: none; /* For modern browsers */
  border: 2px solid #42a5f5;
  border-radius: 0.5rem;
  font-size: 1rem;
  color: #ffffff;
  width: 100%;
}

.native-date-input::-webkit-calendar-picker-indicator {
  filter: invert(100%);
}

.native-date-input:hover {
  border-color: var(--box-bg);
  cursor: pointer;
}

.native-date-input:focus {
  outline: none;
  border-color: var(--box-bg);
}

/* Custom select element */
.custom-select {
  appearance: none; /* Removes native dropdown styling */
  -webkit-appearance: none; /* Chrome/Safari */
  -moz-appearance: none; /* Firefox */
  background-color: var(--bg-gradient-tsp);
  border: 2px solid var(--box-bg);
  border-radius: 1rem;
  font-size: 1rem;
  color: #ffffff;
  width: 100%;
  cursor: pointer;
}

/* Dropdown hover/focus styling */
.custom-select:focus {
  outline: none;
  border-color: var(--box-bg);
}

/* Custom styling for dropdown options */
.custom-select option {
  background: rgba(8,45,64,1);
  color: white;
  border-radius: 0.4rem;
  border: 1px solid #1d435c;
}

.custom-select option:hover {
  filter: brightness(0.9);
  background: #1d435c;
  cursor: pointer;
}

</style>