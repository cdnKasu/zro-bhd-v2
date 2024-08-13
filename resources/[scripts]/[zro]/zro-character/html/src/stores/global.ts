import { defineStore } from "pinia";

export const useGlobalStore = defineStore("app", {
  state: () => ({
    playerID: "",
    characters: [
      {
        name: "",
        citizenid: "",
        phone: 0,
        bank: "",
      },
    ],
  }),
});
