const bobberContainer = document.querySelector(".bobber-container");
const circle = document.getElementById("circle");
const wiggleRoom = 20; // Adjust this value as needed
const easingFactor = 0.15; // Adjust this value for smoother or more responsive movement
// Target X & Y Represents the location of the mouse.
let targetX = window.innerWidth / 2; // Start the circle at the center
let targetY = window.innerHeight / 2;

document.addEventListener("mousemove", (e) => {
    targetX = e.clientX;
    targetY = e.clientY;
});

let isMinigameStarted = false;
let counter = 0;
let onBobber = false;

function DebugLog(m) {
    if (DebugMode.fishing == true) {console.log(m)};
}

function updateCounter() {
    if (onBobber) {
        counter -= 0.65
        if (counter < 0) { counter = 0 };
    } else {
        counter += 1
    };
    checkCounter();
    console.log(counter);
}

function interpolateColor(progress) {
    const colorRanges = [
        { progress: 0, color: [0, 255, 0]},
        // { progress: 18, color: [246, 255, 33] }, // Yellow
        { progress: 25, color: [245, 255, 33] }, // Orange
        { progress: 45, color: [255, 0, 0] } // Red
    ];

    const lowerRange = colorRanges.find(range => progress <= range.progress);
    const upperRange = colorRanges.find(range => progress >= range.progress);

    if (!lowerRange) {
        // Default to Red because progress is above 55.
        return "rgba(255, 0, 0, 0.2)"; // Default to red if progress is out of range
    } 

    if (!upperRange) {
        // Default to green because progress is below 0.
        return "rgba(0, 255, 0, 0.2)"; // Default to red if progress is out of range 
    }

    if (!lowerRange || !upperRange) {
        return "rgba(0, 255, 0, 0.2)"; // Default to red if progress is out of range
    }

    const lowerColor = lowerRange.color;
    const upperColor = upperRange.color;

    const rangeProgress = (progress - lowerRange.progress) / (upperRange.progress - lowerRange.progress);

    const interpolatedColor = lowerColor.map((colorComponent, index) => {
        const lowerComponent = colorComponent;
        const upperComponent = upperColor[index];
        const interpolatedComponent = lowerComponent + (upperComponent - lowerComponent) * rangeProgress;
        return Math.round(interpolatedComponent);
    });

    return `rgba(${interpolatedColor.join(",")}, 0.2)`;
}

const maxCounter = 55; // The maximum allowed value for "counter"

// Called Everytime the counter is updated.
function checkCounter() {
    if (counter > maxCounter) {
        minigameEnded(false); // Fail the minigame
        return true;
    };
}

function updateMinigame() {
    if (isMinigameStarted) {
        const bobberRect = bobberContainer.getBoundingClientRect();
        const circleRect = circle.getBoundingClientRect();
        onBobber = false;

        // Adjust the bounding box comparison with wiggle room
        if (
            bobberRect.left + wiggleRoom - 6 >= circleRect.left &&
            bobberRect.right - wiggleRoom + 2 <= circleRect.right &&
            bobberRect.top + wiggleRoom - 8 >= circleRect.top &&
            bobberRect.bottom - wiggleRoom - 4 <= circleRect.bottom
        ) {
            // counter -= 1; // Decrease counter when on the bobber
            onBobber = true;
        } else {
            interpolateColor(counter);
            // counter += 2; // Increase counter when not on the bobber
            onBobber = false;
        }

        // Interpolate color based on progress
        const color = interpolateColor(counter);

        // Update circle color
        circle.style.backgroundColor = color;

        // Update Counter every 500ms
        setTimeout(updateCounter, 500)
        setTimeout(updateMinigame, 50); // Check every second
    } else {
        // Update circle color
        circle.style.backgroundColor = interpolateColor(counter);
    };
};

function ToggleFishingGameContainer() {
    toggleVisibility('.fishing-container');
};

// startMinigame | time, difficulty
function startMinigame(t, d) {
    if (!t) { 
        t = 15;
    } else {
        if (typeof(t) != "number") { 
            if (!Number(t)) { 
                t = 15;
            } else {
                t = Number(t);
            }
        }
    };
    if (!d || typeof(d) != "number") { d = 1.5};

    ToggleGameContainer();
    ToggleFishingGameContainer();

    setTimeout(() => {
        isMinigameStarted = true;
        updateMinigame();
        // startBobberMovement: time, difficulty //
        startBobberMovement(t, d);
    }, 500);
};

function stopMinigame(wasSuccess) {
    isMinigameStarted = false;
    counter = 0;

    const circle = document.getElementById('circle');
    const bobber = document.getElementById('bobber');
    const bobberRect = bobber.getBoundingClientRect();
    const circleRect = circle.getBoundingClientRect();

    circle.style.transition = `none`;

    if (wasSuccess) {
        circle.style.left = `${bobberRect.left - 9}px`;
        circle.style.top = `${bobberRect.top - 4}px`;

        let isGreen = true;
        const flashInterval = setInterval(() => {
            if (isGreen) {
                circle.style.backgroundColor = 'rgba(0, 255, 0, 0.2)';
            } else {
                circle.style.backgroundColor = 'rgba(0, 200, 55, 0.2)';
            }
            isGreen = !isGreen;
        }, 150); // Flash every 200ms

        setTimeout(() => {
            clearInterval(flashInterval);
            // circle.style.backgroundColor = 'transparent'; // Reset color
            ToggleGameContainer()
            ToggleFishingGameContainer()
        }, 1500); // Flash for 1.5 seconds
    } else {
        circle.style.backgroundColor = 'rgba(255, 0, 0, 0.2)';

        let isRed = true;

        const flashInterval = setInterval(() => {
            if (isRed) {
                circle.style.backgroundColor = 'rgba(255, 0, 0, 0.2)';
            } else {
                circle.style.backgroundColor = 'rgba(200, 0, 55, 0.2)';
            }
            isRed = !isRed;
        }, 150); // Flash every 200ms

        setTimeout(() => {
            clearInterval(flashInterval);
            // circle.style.backgroundColor = 'transparent'; // Reset color
            ToggleGameContainer()
            ToggleFishingGameContainer()
        }, 1500); // Flash for 1.5 seconds
    };

    circle.style.transition = `color 1s ease`;
}

document.addEventListener("mousemove", (e) => {
    if (isMinigameStarted) {
        const currentX = parseFloat(circle.style.left) || targetX;
        const currentY = parseFloat(circle.style.top) || targetY;
    
        const dx = targetX - currentX;
        const dy = targetY - currentY;
    
        const vx = dx;
        const vy = dy;
    
        circle.style.left = `${currentX + vx}px`;
        circle.style.top = `${currentY + vy}px`;
    }
});


function SmoothlyTransitionBobberToNewCoordinate(x, y) {
    // not used, this would be used to map the bobber to the respective in-game coordinate.
};

// params: {wasSuccess: "Did the client win the minigame?"}
function minigameEnded(wasSuccess) {
    // Check null, if null then we will figure out whether,
    // the client successfully stayed below the ${maxCounter} threshold.
    if (!isMinigameStarted) { return; };
    if (wasSuccess == null) {
        if (counter > maxCounter) {
            wasSuccess = false;
        } else {
            wasSuccess = true;
        };
        console.log(`Minigame Ended | Result: ${wasSuccess}`)
    } else {
        if (wasSuccess) {
            console.log("Minigame ended, result was a win!");
        } else {
            console.log("Minigame ended, result was failure.")
        };
    };

    isMinigameStarted = false;

    let post;
    if (wasSuccess == true) { post = "success" } else { post = "failed"}
    
    console.log("posting to the client: " + post)
    $.post(`https://zro-jobs/jobs:minigame_${post}`, JSON.stringify({}));
    
    stopMinigame(wasSuccess);
};

const maxBobberSpeed = 7; // Adjust this value for bobber speed
const boundaryPadding = 80; // Adjust this value for boundary padding
const minBobberSpeed = 3; // Adjust this value for the minimum bobber speed

function getRandomSpeed() {
    return Math.random() * (maxBobberSpeed - minBobberSpeed) + minBobberSpeed;
};

function startBobberMovement(durationInSeconds, difficulty) {
    if (!difficulty) { difficulty = 1.1 };
    const screenWidth = window.innerWidth;
    const screenHeight = window.innerHeight;
    const startX = Math.random() * (screenWidth - boundaryPadding * 2) + boundaryPadding;
    let bobberX = startX;
    let bobberY = 75; // Start at the top

    function moveBobber() {
        if (isMinigameStarted) {
            // Calculate target position within boundaries
            const targetX = (Math.random() * (screenWidth - boundaryPadding * 2) + boundaryPadding);
            const targetY = Math.min(screenHeight - boundaryPadding, bobberY + maxBobberSpeed * 5);
    
            const dx = targetX - bobberX;
            const dy = targetY - bobberY;
    
            const distance = Math.sqrt(dx * dx + dy * dy);
            const speed = getRandomSpeed();
            console.log(speed)
            const numSteps = Math.floor(distance / speed / difficulty); // Number of steps to interpolate
            const stepX = dx / numSteps;
            const stepY = dy / numSteps;
    
            function interpolateStep(step) {
                bobberX += stepX;
                bobberY += stepY;
    
                // Keep bobber within boundaries
                bobberX = Math.max(boundaryPadding, Math.min(screenWidth - boundaryPadding, bobberX));
                bobberY = Math.max(boundaryPadding, Math.min(screenHeight - boundaryPadding, bobberY));
    
                bobberContainer.style.left = `${bobberX}px`;
                bobberContainer.style.top = `${bobberY}px`;
                
                if (!isMinigameStarted) { return; };

                if (step < numSteps) {
                    setTimeout(() => interpolateStep(step + 1), 1000 / 60);
                } else {
                    setTimeout(moveBobber, 1000 / 10); // Move approximately 10 times per second
                };
            };
    
            interpolateStep(0);
        };
    };

    moveBobber();

    // Set up a timer to trigger minigameEnded when durationInSeconds elapses
    setTimeout(() => minigameEnded(), durationInSeconds * 1000);
};

window.addEventListener('message', function (event) {
    var event = event.data;
    console.log(JSON.stringify(event))
    if (event.minigame == 'fishing') {
        startMinigame(event?.time, event?.difficulty);
    };
});

if (DebugMode.fishing.autoStart) { console.log("Debug Mode for Fishing is turned on! AutoStart is enabled!"); startMinigame(); };