<template>
  <v-app theme="dark" v-if="isVisible">
    <component :is="currentView" />
  </v-app>
</template>
<script setup>
import { ref, shallowRef, onMounted, onUnmounted } from "vue";
import { useGlobalStore } from "./stores/global";
import CharacterSelection from "./views/CharacterSelection.vue";

const currentView = shallowRef(CharacterSelection);
const isVisible = ref(false);
const globalStore = useGlobalStore();

const toggleShow = (show = null, view = "" ) => {
  switch (view) {
    case "base":
      currentView.value = CharacterSelection;
      break;
    default:
      break;
  }

  console.log("cock", show, view)

  // Check if show is provided and is a boolean, then set the visibility
  // Otherwise, toggle the current visibility state
  if (typeof show === "boolean") {
    isVisible.value = show;
  } else {
    isVisible.value = !isVisible.value;
  }

  console.log(`Visibility ${show} == ${isVisible.value}`)
};

const setPlayerID = (id) => {
  globalStore.$state.playerID = id;
};

const setChars = (chars) => { 
  console.log("Setting Chars:")
  console.log(chars);
  globalStore.$state.characters = chars;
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
