const translate = {
    "INIT_CORE": "INIT_CORE",
    "INIT_BEFORE_MAP_LOADED": "INIT_BEFORE_MAP_LOADED",
    "INIT_AFTER_MAP_LOADED": "INIT_AFTER_MAP_LOADED",
    "INIT_SESSION": "INIT_SESSION",
}

let loadIndex = 0;
const loadItems = 5;

let currentType = "INIT_BEFORE_MAP_LOADED";

function setLoadingProgress(percentage, currentType) {
    const progressElement = document.getElementById('loading-progress');
    const labelElement = document.getElementById('loading-label');
    
    progressElement.style.width = percentage + '%';
    if (currentType && labelElement.textContent != currentType) {
        labelElement.textContent = translate[currentType];
    }
}

function startInitFunctionOrder(data) {
    loadIndex++;
    currentType = data.type;
};

window.addEventListener('message', function(e) {
    // if(e.data.eventName === 'loadProgress') {
    // 	var num = ((e.data.loadFraction / loadIndex) * 500).toFixed(0)
    //     console.log(e.data.loadFraction);
    //     setLoadingProgress(num, currentType);
    // };

    if(e.data.eventName === 'loadProgress') {
    	var num = ((e.data.loadFraction / loadIndex) * 500).toFixed(0)
        console.log(e.data.loadFraction);
        setLoadingProgress(num, currentType);
    };

    if(e.data.eventName === "startInitFunctionOrder") { 
        startInitFunctionOrder(e.data);
    };
});