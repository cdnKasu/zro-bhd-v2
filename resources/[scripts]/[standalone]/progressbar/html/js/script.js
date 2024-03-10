var cancelledTimer = null;

$('document').ready(function() {

    // Get the reference to the div element
    const divElement = document.querySelector(".progress-time");

    // Define global variables
    let intervalFunction;
    let currentValue;

    // Function to start the animation
    function startAnimation(duration) {
        // Clear any previous animation interval
        $(".progress-time").css({"color": "white"});
        clearInterval(intervalFunction);
    
        // Set the initial value
        const startValue = duration;
        currentValue = startValue;
        divElement.textContent = (currentValue / 1000).toFixed(0) + "s"; // Convert to seconds and fix decimal places
    
        // Calculate the decrement value per interval
        const decrement = (startValue / duration) * 100;
    
        // Create an interval function to update the value
        intervalFunction = setInterval(() => {
            // Update the current value
            currentValue = currentValue - 100 / 1000;
        
            // console.log(currentValue)

            // Check if the animation is completed
            if (currentValue <= 0) {
                currentValue = 0;
                clearInterval(intervalFunction);
            }
            
            // Update the content of the div element
            divElement.textContent = currentValue.toFixed(0) + "s"; // Convert to seconds and fix decimal places
        }, 100);
    }

    // Function to cancel the animation
    function cancelAnimation() {
        clearInterval(intervalFunction);
        $(".progress-time").css({"color": "rgba(235, 128, 128, 0.753)"});
    }

    Progressbar = {};

    Progressbar.Progress = function(data) {
        clearTimeout(cancelledTimer);
        $("#progress-label").text(data.label);

        startAnimation(data.duration / 1000, 0, data.duration)

        $(".progress-container").fadeIn('fast', function() {
            $("#progress-bar").stop().css({"width": 0, "background-color": "#7af5a0"}).animate({
              width: '100%'
            }, {
              duration: parseInt(data.duration),
              complete: function() {
                $(".progress-container").fadeOut('fast', function() {
                    $('#progress-bar').removeClass('cancellable');
                    $("#progress-bar").css("width", 0);
                    $.post('https://progressbar/FinishAction', JSON.stringify({
                        })
                    );
                })
              }
            });
        });
    };

    Progressbar.ProgressCancel = function() {
        $("#progress-label").text("Cancelled!");
        // ${.progress-bar'}.stop().css( {"width": "100%", "background-color": "rgba(235, 128, 128, 0.753)"});
        // $("#progress-bar").stop().css( {"width": "100%", "color": "rgba(235, 128, 128, 0.753)"});
        $("#progress-bar").stop().css( {"width": "100%", "background-color": "rgba(235, 128, 128, 0.753)"});
        $('#progress-bar').removeClass('cancellable');

        cancelAnimation();

        cancelledTimer = setTimeout(function () {
            $(".progress-container").fadeOut('fast', function() {
                $("#progress-bar").css("width", 0);
                $.post('https://progressbar/CancelAction', JSON.stringify({
                    })
                );
            });
        }, 1000);
    };

    Progressbar.CloseUI = function() {
        $('.main-container').fadeOut('fast');
    };
    
    window.addEventListener('message', function(event) {
        switch(event.data.action) {
            case 'progress':
                Progressbar.Progress(event.data);
                break;
            case 'cancel':
                Progressbar.ProgressCancel();
                break;
        }
    });
});