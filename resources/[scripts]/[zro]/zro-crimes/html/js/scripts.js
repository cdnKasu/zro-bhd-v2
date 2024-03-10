window.onload = ('message', (e) => {
    const cardcontent = document.querySelector(".card-writing");
    const cardcontainer = document.querySelector('.card-container');
    const card = document.querySelector(".handheld-card");
    const cardhidebutton = document.querySelector(".hide-card");

    let handDrawnLetters = {
        '0': "0_drawn",
        '1': "1_drawn",
        '2': "2_drawn",
        '3': "3_drawn",
        '4': "4_drawn",
        '5': "5_drawn",
        '6': "6_drawn",
        '7': "7_drawn",
        '8': "8_drawn",
        '9': "9_drawn",
        '<': "less_than_drawn",
        ':': "colon_drawn",
        ';': "semi_colon_drawn",
        '>': "greater_than_drawn",
    }
    
    function ToggleCardVisibility(state) {
        if (state) {
            cardcontainer.style.display = "flex"; // Show the card container
            card.style.display = "flex"; // Show the card
            cardcontent.style.display = 'flex';
        } else {
            cardcontainer.style.display = "none"; // Hide the card container
            card.style.display = "none"; // Hide the card
            cardcontent.style.display = "none";
            $.post('https://zro-crimes/resetnuifocus', JSON.stringify({}));
        }
    }
    
    function PopulateAndDisplayCard(text_one, text_two) {
        if (!text_one) { console.log("text_one is invalid."); };
        if (!text_two) { console.log("text_two is invalid."); };
        
        if (handDrawnLetters[text_one] && handDrawnLetters[text_two]) {
            let letter_one = handDrawnLetters[text_one];
            let letter_two = handDrawnLetters[text_two];
            // Clear Card Content
            cardcontent.innerHTML = "";
            // Add New Card Content:
            cardcontent.innerHTML = `
                <img src="img/hand_drawn_letters/${letter_one}.png" alt="${text_one}" class="hand-drawn-letter">
                <img src="img/hand_drawn_letters/${letter_two}.png" alt="${text_two}" class="hand-drawn-letter">
            `;
            ToggleCardVisibility(true);
        } else {
            console.log(`text_one: ${text_one}, text_two: ${text_two},  | One of these doesn't properly correspond to value to put on a card.`)
        };
    };    


    cardhidebutton.addEventListener('click', function(event) {
        // Event handler logic here
        ToggleCardVisibility(false);
    });

    window.addEventListener('message', (event) => {
        if (event.data.action === 'showcard') {
            let letter_one = event.data.letter_one;
            let letter_two = event.data.letter_two;
            PopulateAndDisplayCard(letter_one, letter_two);
        };
    });
});