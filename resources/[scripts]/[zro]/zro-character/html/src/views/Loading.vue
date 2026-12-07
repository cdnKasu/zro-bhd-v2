<template>
    <div id="app">
        <div class="loading-container" id="loading-container">
            <div class="loading-spinner"></div>
            <div class="loading-text">Loading Characters...</div>
        </div>
    </div>
</template>
  
<script setup lang="ts">
import { inject } from "vue";
import api from "../api/axios";
const toggleShow = <Function>inject('toggleShow');

async function finishedLoading() {
    console.log("Showing Loading Screen");
    toggleShow(null, "select");
}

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

.loading-container { 
    height: 100%;
    width: 100%;
    font-size: 2.5rem;
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: 1rem;
    align-items: center;
    transition: background .5s ease-out;
	background: linear-gradient(159deg, rgba(23,28,24,1) 0%, rgba(8,45,64,1) 35%, rgba(6,56,56,1) 79%, rgba(17,51,31,1) 100%);
	background-size: 300% 300%;
	animation: gradient 5s ease infinite;
}

@keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
}

.loading-spinner { 
    border: 12px solid #00000031;
    border-radius: 50%;
    border-top: 12px solid var(--box-bg);
    width: 120px;
    height: 120px;
    animation: spin 0.9s linear infinite;
    transition: opacity .5s ease-out;
    opacity: 1;
    z-index: 9999;
}

@keyframes gradient {
	0% {
		background-position: 0% 50%;
	}
	50% {
		background-position: 100% 50%;
	}
	100% {
		background-position: 0% 50%;
	}
}

</style>