<template>
  <div id="app">
    <component :is="currentView" v-if="isVisible"></component>
  </div>
</template>

<script setup>
import { ref, shallowRef, onMounted, onUnmounted, provide } from "vue";
import { useGlobalStore } from "./stores/global";
import CharacterSelection from "./views/CharacterSelection.vue";
import Welcome from "./views/Welcome.vue";
import Loading from "./views/Loading.vue";
let currentView = shallowRef(Loading);
const isVisible = ref(false);
const globalStore = useGlobalStore();

const toggleShow = (show = null, view = "") => {
  console.log(`Requested View: ${view}`);

  switch (view) {
    case "welcome":
      currentView.value = Welcome;
      currentView = shallowRef(Welcome);
      globalStore.$state.currentView = "welcome";
      break;
    case "loading":
      currentView.value = Loading;
      currentView = shallowRef(Loading);
      globalStore.$state.currentView = "loading";
      break;
    case "select":
      currentView.value = CharacterSelection;
      currentView = shallowRef(CharacterSelection);
      globalStore.$state.currentView = "select";
      break;
    default:
      break;
  }

  console.log("Current view is set to:", globalStore.$state.currentView);

  // Set the visibility based on provided value or toggle the current state
  if (typeof show === "boolean") {
    isVisible.value = show;
  } else {
    // Ensuring visibility is always true when changing view
    isVisible.value = true;
  }

  console.log(`Visibility set to: ${isVisible.value}`);
};

// Provide the toggleShow function to child components
provide('toggleShow', toggleShow);

const setPlayerID = (id) => {
  globalStore.$state.playerID = id;
};

const setChars = (chars) => { 
  console.log("Setting Chars:")
  console.log(chars);
  globalStore.$state.characters = chars;
  setTimeout(() => {
    toggleShow(null, "welcome");
  }, 5000);
}

const handlers = {
  toggleShow: (itemData) => {
    console.log("toggleShow");
    console.log(JSON.stringify(itemData))

    if (itemData.payload?.length > 0 && itemData.payload.view) {
      toggleShow(itemData.payload.visibility || !isVisible.value, itemData.payload.view || null);
    } else {
      toggleShow(itemData.payload.visibility || !isVisible.value);
    }
  },
  setPlayerID: (itemData) => {
    if (itemData.data) {
      setPlayerID(itemData.data);
    }
  },
  setChars: (itemData) => {
    if (itemData.data) {
      setChars(itemData.data);
    }
  },
};

const handleMessageListener = (event) => {
  const itemData = event?.data;
  if (handlers[itemData.type]) handlers[itemData.type](itemData);
};

onMounted(() => {
  window.addEventListener("message", handleMessageListener);
});

onUnmounted(() => {
  window.removeEventListener("message", handleMessageListener);
});
</script>
<style>
::-webkit-scrollbar {
  width: 0;
  display: inline !important;
}
.v-application {
  background: rgb(0, 0, 0, 0.1) !important;
}

:root {
  color-scheme: none !important;
}
</style>
