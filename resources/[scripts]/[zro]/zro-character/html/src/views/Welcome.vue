<template>
    <div id="app">
        <div class="welcome-page" id="welcome-page"
            @click="showSelect"
        >
            <div class="header">
                Welcome to Ziro!
            </div>
            <div class="footer">
                Press <span class="key">Enter</span> To Play!
            </div>
        </div>
    </div>
</template>
  
<script setup lang="ts">
import { ref, onMounted, onUnmounted, inject } from "vue";
import { useGlobalStore } from "../stores/global";
import api from "../api/axios";

// Inject the toggleShow function provided by App.vue
const toggleShow = <Function>inject('toggleShow');
const globalStore = useGlobalStore();

async function showSelect() {
    console.log("Showing Loading Screen")
    toggleShow(null, 'select');
}



const handleKeydown = (event) => {
  if (event.key === 'Enter') {
    console.log("Pressed Enter!")
    console.log(globalStore.$state)

    
  };
};

const fadeInClient = async () => {
    try {
        await api.post("screenFade");
    } catch (error) {
        await api.post("error", error.message);
    }
}

onMounted(() => {
  window.addEventListener('keydown', handleKeydown);
  let welcomePage = document.getElementById("welcome-page");
    if (welcomePage) {
        // Ensure the class is added correctly
        setTimeout(() => {
            welcomePage?.classList.add("visible");
            fadeInClient();
        }, 0); // Fade in after 5 seconds
    }
});

onUnmounted(() => {
  window.removeEventListener('keydown', handleKeydown);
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

.welcome-page {
    height: 100%;
    width: 100%;
    font-size: 2.5rem;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    align-items: center;
    opacity: 0; /* Start hidden */
    transition: opacity 1s ease-in-out; /* Fade-in transition */
    visibility: hidden; /* Ensure it does not interfere with layout */
}

.welcome-page.visible {
    opacity: 1; /* Make visible */
    visibility: visible; /* Ensure it is visible */
}

.welcome-page .header { 
    width: 100%;
    font-size: 3rem;
}

.welcome-page .footer { 
    width: 100%;
    padding: 3rem;
    display: flex;
    justify-content: center;
    align-items: center;
    background: linear-gradient(0deg,#49d5ff24,#49d5ff21,#49d5ff1a,#49d5ff1a,#49d5ff14,#49d5ff0f,#49d5ff08,transparent);  
}

.welcome-page .key { 
    padding: .75rem;
    padding-bottom: .25rem;
    padding-top: .25rem;
    background-color: #49d5ff57;
    border: 2px solid #49d5ff9f;
    margin-right: 1rem;
    margin-left: 1rem;
    border-radius: 0.6rem;
}
</style>