<template>
  <div id="app">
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
          v-for="(character, index) in globalStore.$state.characters"
          :key="index"
          class="character-box"
          @click="selectCharacter(character.citizenid)"
          @mouseenter="hoveredCharacter(character.citizenid)"
        >
          <div class="box-content">
            <div class="delete-character-icon">
              <div class="delete-char-button"  @click="deleteCharacter(character.citizenid, false)">
                <img class="trash-icon" src="../assets/trash-can.png">
              </div>
            </div>
            <div class="character-icon">
              <img class="character-image" src="https://i.ibb.co/WFTWxzZ/BLAKE.png">
            </div>
            <div class="character-information">
              <p class="character-name">{{ character.name }}</p>
              <p class="character-data"><div class="key">SID: </div>{{ character.citizenid }}</p>
              <p class="character-data"><div class="key">Phone: </div>{{ character.phone }}</p>
              <p class="character-data"><div class="key">Bank: </div>{{ character.bank }}</p>
            </div>
          </div>
        </div>
        <div class="character-box add-character-box"
          @click="addCharacter" 
          @mouseenter="hoveredCharacter(-1)"
        >
          <div class="box-add-character">
            <p>+</p>
          </div>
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
import { FontAwesomeIcon } from '@fortawesome/vue-fontawesome'
let maxCharacters = 4;
interface Character {
  citizenid: string;
  cid: number;
  name: string;
  charinfo: string;
  last_updated: string;
}

let characters: Character[] = [
  {
    citizenid: '1001',
    cid: 1,
    name: 'Bartholomew Thompson',
    charinfo:
      '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
    last_updated: '2024-07-24 21:08:40',
  },
  {
    citizenid: '1002',
    cid: 2,
    name: 'Michael Ina',
    charinfo:
      '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
    last_updated: '2024-07-24 21:08:40',
  },
  {
    citizenid: '1003',
    cid: 3,
    name: 'James Murphyth',
    charinfo:
      '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
    last_updated: '2024-07-24 21:08:40',
  },
  {
    citizenid: '1004',
    cid: 4,
    name: 'Boom Boppitybopbopboompowington',
    charinfo:
      '{"account":"US02QBCore5287190372","gender":0,"phone":"8339348991","birthdate":"2004-01-02","nationality":"USA","backstory":"placeholder backstory","cid":"1","firstname":"Kylend","lastname":"Dev"}',
    last_updated: '2024-07-24 21:08:40',
  },
  // Default Data / Structure
]

const globalStore = useGlobalStore();

const selectCharacter = async (cid) => {
  try {
    await api.post("selectCharacter", cid);
  } catch (error) {
    await api.post("error", error.message);
  }
}

const deleteCharacter = async (cid, confirmed) => {
  // Show Modal?

  if (!confirmed) { 

    deleteCharacter(cid, true);
    return;
  };
  
  try {
    await api.post("deleteCharacter", cid);
  } catch (error) {
    await api.post("error", error.message);
  }
}


const addCharacter = async () => {
  if (characters.length < maxCharacters) {
    const newCharacter = {
      citizenid: `100${characters.length + 1}`,
      cid: characters.length + 1,
      name: `Character ${characters.length + 1}`,
      charinfo: `{"account":"NewAccount","gender":0,"phone":"0000000000","birthdate":"2000-01-01","nationality":"USA","backstory":"New character backstory","cid":"${characters.length + 1}","firstname":"New","lastname":"Character"}`,
      last_updated: new Date().toISOString(),
    };
    characters.push(newCharacter);
  } else {
    alert('Maximum of 4 characters reached. Buy more slots on tebex!');
  }
}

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
  background: linear-gradient(
    180deg, #49d5ff24,#49d5ff21,#49d5ff1a,#49d5ff1a, #49d5ff14, #49d5ff0f, #49d5ff08, transparent
  );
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
  justify-content: center;
  align-items: center;
  gap: 4rem;
  padding: 3rem;
  background: linear-gradient(0deg,#49d5ff24,#49d5ff21,#49d5ff1a,#49d5ff1a,#49d5ff14,#49d5ff0f,#49d5ff08,transparent);
}

.character-box {
  position: relative;
  overflow: hidden;
  width: var(--box-width);
  height: var(--box-height);
  background-color: var(--box-bg);
  border-radius: var(--box-border-radius);
  display: flex;
  justify-content: center;
  align-items: center;
  cursor: pointer;
  transition: transform 0.3s ease, box-shadow 0.3s ease;
  border: 2px solid var(--box-border-color);
  flex-direction: column;
}

.character-box:hover {
  transform: scale(1.05);
  box-shadow: 0 0.024rem 1rem var(--box-shadow-color);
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
  box-shadow: 0 0.024rem 1rem rgba(66, 194, 226, 0.7);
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
  position: absolute;
  border-radius: 0.6rem;
  justify-content: flex-end;
  padding: 0.6rem;
}

.delete-char-button { 
  height: fit-content;
  background: var(--box-bg);
  padding: 0.4rem;
  display: flex;
  justify-content: center;
  align-items: center;
  border-radius: 0.6rem;
  border: 2px solid red;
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
  flex-direction: row;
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
</style>