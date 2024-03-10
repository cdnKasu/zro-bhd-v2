MultiCharacters = {}
var selectedChar = null;
var WelcomePercentage = "30vh"
var Loaded = false;
var clickDisable = false;

// Bad word list found from: https://github.com/MauriceButler/badwords/blob/master/array.js
const profList = [
    "4r5e",
    "5h1t",
    "5hit",
    "a55",
    "anal",
    "anus",
    "ar5e",
    "arrse",
    "arse",
    "ass",
    "ass-fucker",
    "asses",
    "assfucker",
    "assfukka",
    "asshole",
    "assholes",
    "asswhole",
    "a_s_s",
    "b!tch",
    "b00bs",
    "b17ch",
    "b1tch",
    "ballbag",
    "balls",
    "ballsack",
    "bastard",
    "beastial",
    "beastiality",
    "bellend",
    "bestial",
    "bestiality",
    "bi+ch",
    "biatch",
    "bitch",
    "bitcher",
    "bitchers",
    "bitches",
    "bitchin",
    "bitching",
    "bloody",
    "blow job",
    "blowjob",
    "blowjobs",
    "boiolas",
    "bollock",
    "bollok",
    "boner",
    "boob",
    "boobs",
    "booobs",
    "boooobs",
    "booooobs",
    "booooooobs",
    "breasts",
    "buceta",
    "bugger",
    "bum",
    "bunny fucker",
    "butt",
    "butthole",
    "buttmuch",
    "buttplug",
    "c0ck",
    "c0cksucker",
    "carpet muncher",
    "cawk",
    "chink",
    "cipa",
    "cl1t",
    "clit",
    "clitoris",
    "clits",
    "cnut",
    "cock",
    "cock-sucker",
    "cockface",
    "cockhead",
    "cockmunch",
    "cockmuncher",
    "cocks",
    "cocksuck",
    "cocksucked",
    "cocksucker",
    "cocksucking",
    "cocksucks",
    "cocksuka",
    "cocksukka",
    "cok",
    "cokmuncher",
    "coksucka",
    "coon",
    "cox",
    "crap",
    "cum",
    "cummer",
    "cumming",
    "cums",
    "cumshot",
    "cunilingus",
    "cunillingus",
    "cunnilingus",
    "cunt",
    "cuntlick",
    "cuntlicker",
    "cuntlicking",
    "cunts",
    "cyalis",
    "cyberfuc",
    "cyberfuck",
    "cyberfucked",
    "cyberfucker",
    "cyberfuckers",
    "cyberfucking",
    "d1ck",
    "damn",
    "dick",
    "dickhead",
    "dildo",
    "dildos",
    "dink",
    "dinks",
    "dirsa",
    "dlck",
    "dog-fucker",
    "doggin",
    "dogging",
    "donkeyribber",
    "doosh",
    "duche",
    "dyke",
    "ejaculate",
    "ejaculated",
    "ejaculates",
    "ejaculating",
    "ejaculatings",
    "ejaculation",
    "ejakulate",
    "f u c k",
    "f u c k e r",
    "f4nny",
    "fag",
    "fagging",
    "faggitt",
    "faggot",
    "faggs",
    "fagot",
    "fagots",
    "fags",
    "fanny",
    "fannyflaps",
    "fannyfucker",
    "fanyy",
    "fatass",
    "fcuk",
    "fcuker",
    "fcuking",
    "feck",
    "fecker",
    "felching",
    "fellate",
    "fellatio",
    "fingerfuck",
    "fingerfucked",
    "fingerfucker",
    "fingerfuckers",
    "fingerfucking",
    "fingerfucks",
    "fistfuck",
    "fistfucked",
    "fistfucker",
    "fistfuckers",
    "fistfucking",
    "fistfuckings",
    "fistfucks",
    "flange",
    "fook",
    "fooker",
    "fuck",
    "fucka",
    "fucked",
    "fucker",
    "fuckers",
    "fuckhead",
    "fuckheads",
    "fuckin",
    "fucking",
    "fuckings",
    "fuckingshitmotherfucker",
    "fuckme",
    "fucks",
    "fuckwhit",
    "fuckwit",
    "fudge packer",
    "fudgepacker",
    "fuk",
    "fuker",
    "fukker",
    "fukkin",
    "fuks",
    "fukwhit",
    "fukwit",
    "fux",
    "fux0r",
    "f_u_c_k",
    "gangbang",
    "gangbanged",
    "gangbangs",
    "gaylord",
    "gaysex",
    "goatse",
    "God",
    "god-dam",
    "god-damned",
    "goddamn",
    "goddamned",
    "hardcoresex",
    "hell",
    "heshe",
    "hoar",
    "hoare",
    "hoer",
    "homo",
    "hore",
    "horniest",
    "horny",
    "hotsex",
    "jack-off",
    "jackoff",
    "jap",
    "jerk-off",
    "jism",
    "jiz",
    "jizm",
    "jizz",
    "kawk",
    "knob",
    "knobead",
    "knobed",
    "knobend",
    "knobhead",
    "knobjocky",
    "knobjokey",
    "kock",
    "kondum",
    "kondums",
    "kum",
    "kummer",
    "kumming",
    "kums",
    "kunilingus",
    "l3i+ch",
    "l3itch",
    "labia",
    "lust",
    "lusting",
    "m0f0",
    "m0fo",
    "m45terbate",
    "ma5terb8",
    "ma5terbate",
    "masochist",
    "master-bate",
    "masterb8",
    "masterbat*",
    "masterbat3",
    "masterbate",
    "masterbation",
    "masterbations",
    "masturbate",
    "mo-fo",
    "mof0",
    "mofo",
    "mothafuck",
    "mothafucka",
    "mothafuckas",
    "mothafuckaz",
    "mothafucked",
    "mothafucker",
    "mothafuckers",
    "mothafuckin",
    "mothafucking",
    "mothafuckings",
    "mothafucks",
    "mother fucker",
    "motherfuck",
    "motherfucked",
    "motherfucker",
    "motherfuckers",
    "motherfuckin",
    "motherfucking",
    "motherfuckings",
    "motherfuckka",
    "motherfucks",
    "muff",
    "mutha",
    "muthafecker",
    "muthafuckker",
    "muther",
    "mutherfucker",
    "n1gga",
    "n1gger",
    "nazi",
    "nigg3r",
    "nigg4h",
    "nigga",
    "niggah",
    "niggas",
    "niggaz",
    "nigger",
    "niggers",
    "nob",
    "nob jokey",
    "nobhead",
    "nobjocky",
    "nobjokey",
    "numbnuts",
    "nutsack",
    "orgasim",
    "orgasims",
    "orgasm",
    "orgasms",
    "p0rn",
    "pawn",
    "pecker",
    "penis",
    "penisfucker",
    "phonesex",
    "phuck",
    "phuk",
    "phuked",
    "phuking",
    "phukked",
    "phukking",
    "phuks",
    "phuq",
    "pigfucker",
    "pimpis",
    "piss",
    "pissed",
    "pisser",
    "pissers",
    "pisses",
    "pissflaps",
    "pissin",
    "pissing",
    "pissoff",
    "poop",
    "porn",
    "porno",
    "pornography",
    "pornos",
    "prick",
    "pricks",
    "pron",
    "pube",
    "pusse",
    "pussi",
    "pussies",
    "pussy",
    "pussys",
    "rectum",
    "retard",
    "rimjaw",
    "rimming",
    "s hit",
    "s.o.b.",
    "sadist",
    "schlong",
    "screwing",
    "scroat",
    "scrote",
    "scrotum",
    "semen",
    "sex",
    "sh!+",
    "sh!t",
    "sh1t",
    "shag",
    "shagger",
    "shaggin",
    "shagging",
    "shemale",
    "shi+",
    "shit",
    "shitdick",
    "shite",
    "shited",
    "shitey",
    "shitfuck",
    "shitfull",
    "shithead",
    "shiting",
    "shitings",
    "shits",
    "shitted",
    "shitter",
    "shitters",
    "shitting",
    "shittings",
    "shitty",
    "skank",
    "slut",
    "sluts",
    "smegma",
    "smut",
    "snatch",
    "son-of-a-bitch",
    "spac",
    "spunk",
    "s_h_i_t",
    "t1tt1e5",
    "t1tties",
    "teets",
    "teez",
    "testical",
    "testicle",
    "tit",
    "titfuck",
    "tits",
    "titt",
    "tittie5",
    "tittiefucker",
    "titties",
    "tittyfuck",
    "tittywank",
    "titwank",
    "tosser",
    "turd",
    "tw4t",
    "twat",
    "twathead",
    "twatty",
    "twunt",
    "twunter",
    "v14gra",
    "v1gra",
    "vagina",
    "viagra",
    "vulva",
    "w00se",
    "wang",
    "wank",
    "wanker",
    "wanky",
    "whoar",
    "whore",
    "willies",
    "willy",
    "xrated",
    "xxx",
];

function hasWhiteSpace(s) {
    return /\s/g.test(s);
}

$(document).ready(function (){
    window.addEventListener('message', function (event) {
        var data = event.data;
        if (data.action == "ui") {
            if (data.toggle) {
                start()
            } else {
                $('.container').fadeOut(250);
                MultiCharacters.resetAll();
            }
        }
        if (data.action == "setupCharacters") {
            setupCharacters(event.data.characters)
        }
        if (data.action == "logout") {
            refreshCharacters()
            start()
        }
        if (data.action == "setupCharInfo") {
            setupCharInfo(event.data.chardata)
        }
        if (data.action == "activeClick") {
            loadingCharacter(false);
        }
        if (data.action == "activeLoading") {
            loadingCharacter(true);
        }
    });
    $('.datepicker').datepicker();
});

loadingCharacter = function(val) {
    if (val) {
        $(".welcomescreen").fadeIn(150);
        $("#loading-text").html("Loading...");
        clickDisable = true;
    } else {
        $(".welcomescreen").fadeOut(150);
        $("#loading-text").html("");
        clickDisable = false;
        if (selectedChar !== null) {
            $('.char-selector').css({"visibility":"visible"})
        } else {
            // $('.char-selector').css({"visibility":"hidden"});
            resetCharSelector()
        }
    }
}

$('.char-selector').click(function(){
    setTimeout(function(){
        if ($('.char-buttons').css("visibility") == "visible") {
            $('.char-buttons').css({"visibility":"visible"}).animate({opacity:1.0},1000);
        } else {
            $('.char-buttons').css({"visibility":"visible"}).animate({opacity:1.0},1000);
        }
	}, 1500);
});

bodyclick = function(){
    if (clickDisable) {
        return false;
    }   
}


resetCharSelector = function() {
	setTimeout(function(){
        // $('.char-selector').css({"visibility":"hidden"}) 
        $('.char-buttons').css({"visibility":"visible"}).animate({opacity:1.0}, 500);
	}, 250);
}

loadingIcon = function(time) {
    var originalText = "Loading...";
    var loadingProgress = 0;
    var loadingDots = 0;
    document.getElementById("loading-circle").style.visibility = "visible";
    $("#loading-text").html(originalText);
    var DotsInterval = setInterval(function() {
        $("#loading-text").append(".");
        loadingDots++;
        loadingProgress++;
        if (loadingProgress == 3) {
            originalText = "Loading."
            $("#loading-text").html(originalText);
        }
        if (loadingProgress == 4) {
            originalText = "Loading.."
            $("#loading-text").html(originalText);
        }
        if (loadingProgress == 6) {
            originalText = "Loading..."
            $("#loading-text").html(originalText);
        }
        if(loadingDots == 4) {
            $("#loading-text").html(originalText);
            loadingDots = 0;
        }
    }, 500);

    setTimeout(function(){
        clearInterval(DotsInterval);
        loadingProgress = 0;
        originalText = "Initializing...";
    }, time);//2000);
}

$(document).ready(function(){
    $('.collapsible').collapsible();
    $('.tooltipped').tooltip()
});
      

let test = true

start = function() {
    setTimeout(function(){
        $('.container').fadeIn();
    }, 4000)
    MultiCharacters.resetAll();
    setTimeout(function(){
       SelectionMenu();
    }, test && 1 || 1000);
}

SelectionMenu = function() {
    $('.main-select').fadeIn(100);
    setTimeout(() => {
        $('.mid-account').css({"display":"block"}).animate({right: 0+"vh",}, test && 1 || 2500); 
        $('.mid-characters').css({"display":"block"}).animate({left: 0+"vh",}, test && 1 || 2500);
    }, 200);
}

setAllHide = function(val) {
    $('.playerinfoslot').each(function(i, obj) {
       let inf = $(obj).find( ".pinfodata p" )
       let btn = $(obj).find( ".hidebtn" )
       if (val) {
           $(inf).addClass('hideinfo')
           $(btn).html('visibility_off')
        } else {
            $(inf).removeClass('hideinfo')
            $(btn).html('visibility')
        }
    });
}

$(".hidebtn").click(function(){
    let val = $('.'+$(this).data("val"))
    if (val.hasClass('hideinfo')) {
        val.removeClass('hideinfo')
        $(this).html('visibility')
    } else {
        val.addClass('hideinfo')
        $(this).html('visibility_off')
    }
});

$(".mid-account").hover(
    function(){
        $('.mid-account .borderSelect').stop().animate({height:100+'vh',}, 500);
    },
    function(){
        $('.mid-account .borderSelect').stop().animate({height:0+'vh',}, 500);  
    }
);

$(".mid-characters").hover(
    function(){
        $('.mid-characters .borderSelect').stop().animate({height:100+'vh',}, 500);  
    },
    function(){
        $('.mid-characters .borderSelect').stop().animate({height:0+'vh',}, 500);  
    }
);

$(document).on('click', '.mid-account', function(e) {
	$.post('https://zro-multicharacter/Quit');
});

$('.backbtn').click(function(e){
    $.post('https://zro-multicharacter/activeBlur');
    $('.container').hide(400);
	$('.char-buttons').fadeOut(300);
    setTimeout(() => {
        start();
    }, 500);  
   $(selectedChar).removeClass("char-selected");
        selectedChar = null;
        $("#play").css({"display":"none"});
        $("#delete").css({"display":"none"});
        //MultiCharacters.fadeInDown('.character-info', '-80%', 400);
        $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
                cData: "delete"
        }));
        clickDisable = true;
		$('.char-buttons').fadeOut(300);	
 
});

let accountOpen = false;

$('#pcharselect').click(function(e){
    e.preventDefault();
    document.getElementById("loading-circle").style.visibility = "visible";
    $('.main-select').fadeOut(1000);
    setTimeout(() => {   
        loadingIcon(2000);   
        setTimeout(function(){
            $.post('https://zro-multicharacter/setupCharacters');
            setTimeout(function(){
                MultiCharacters.resetAll();
                document.getElementById("loading-circle").style.visibility = "hidden";
                $(".welcomescreen").fadeOut(150);
                $('.bars').fadeIn(1000);
                //MultiCharacters.fadeInDown('.character-info', '20%', 400);
                $('.characters-list').css({"visibility":"visible"});
                document.querySelector('.characters-list').classList.add('fade-in');
                $.post('https://zro-multicharacter/removeBlur');
            }, 2000);
        }, 2000);
    }, 500);
});

var currentSelectedPlayerData = null;

function setupCharInfo(cData) {
    if (cData == 'empty') {
        // $('a.char-info').attr('data-tooltip','<div class="tooltipchar" id="tooltipchar"><span id="no-char">You do not have a character created in this slot</span></div>');
        // $('.char-info').tooltip();
        // $('.char-info').addClass('disabled');
        $('.char-delete').addClass('disabled');
        let infoMenuElem = document.getElementById("info-menu");
        infoMenuElem.innerHTML = `<div>No character selected.</div>`
        let plyBtnIcon = document.querySelector(".play-button-icon");
        plyBtnIcon.innerHTML = `person_add`
        const playButton = document.getElementById("play-button");
        // Modify the data-tooltip attribute value
        playButton.setAttribute("data-tooltip", "Create Character");
    } else {
        var gender = "Male";
        if (cData.charinfo.gender == 1) { gender = "Female" };
        $('.char-info').removeClass('disabled')
        $('.char-delete').removeClass('disabled')
        currentSelectedPlayerData = {
            name: cData.charinfo.firstname+` `+cData.charinfo.lastname,
            birthdate: cData.charinfo.birthdate,
            gender: gender,
        }
        let infoMenuElem = document.getElementById("info-menu");
        infoMenuElem.innerHTML = `
            <div class="info-menu-character-name">Name: ${currentSelectedPlayerData.name}</div>
            <div class="info-menu-character-gender">Gender: ${currentSelectedPlayerData.gender}</div>
            <div class="info-menu-character-birthdate">Birthdate: ${currentSelectedPlayerData.birthdate}</div>
        `
        let plyBtnIcon = document.querySelector(".play-button-icon");
        plyBtnIcon.innerHTML = `play_arrow`;
        const playButton = document.getElementById("play-button");

        // Modify the data-tooltip attribute value
        playButton.setAttribute("data-tooltip", "Choose Character");
    }
};

function setupCharacters(characters) {
    $.each(characters, function(index, char){
        $('#char-'+char.cid).html("");
        $('#char-'+char.cid).data("citizenid", char.citizenid);
        setTimeout(function(){
            $('#char-'+char.cid).html('<span id="slot-icon2" class="material-icons">person</span><span id="slot-name">'+char.charinfo.firstname+' '+char.charinfo.lastname+'</span>');
            $('#char-'+char.cid).data('cData', char)
            $('#char-'+char.cid).data('cid', char.cid)
        }, 100)
    })
}

$(document).on('click', '.character', function(e) {
    if ($(this).hasClass('blocked')) {
        return
    }
	
    var cDataPed = $(this).data('cData');
    e.preventDefault();
    resetCharSelector();
    

    if (selectedChar === null) {
        selectedChar = $(this);
        if ((selectedChar).data('cid') == "") {
            $(selectedChar).addClass("char-selected");
            setupCharInfo('empty')
            $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
                cData: cDataPed
            }));
            clickDisable = true;
        } else {
            $(selectedChar).addClass("char-selected");
            setupCharInfo($(this).data('cData'))
            $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
                cData: cDataPed
            }));
            clickDisable = true;
        }
		setTimeout(function(){
	        $('.char-buttons').fadeIn(300);
        }, 100);
    } else if ($(selectedChar).attr('id') !== $(this).attr('id')) {
        $(selectedChar).removeClass("char-selected");
        selectedChar = $(this);
        if ((selectedChar).data('cid') == "") {
            $(selectedChar).addClass("char-selected");
            setupCharInfo('empty')
            $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
                cData: cDataPed
            }));
            clickDisable = true;
        } else {
            $(selectedChar).addClass("char-selected");
            setupCharInfo($(this).data('cData'))
            $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
                cData: cDataPed
            }));
            clickDisable = true;
        }
		setTimeout(function(){
	        $('.char-buttons').fadeIn(300);
        }, 100);
    } else if ($(selectedChar).attr('id') === $(this).attr('id')) { 
        $(selectedChar).removeClass("char-selected");
        selectedChar = null;
        $("#play").css({"display":"none"});
        $("#delete").css({"display":"none"});
        //MultiCharacters.fadeInDown('.character-info', '-80%', 400);
        $.post('https://zro-multicharacter/cDataPed', JSON.stringify({
            cData: "delete"
        }));
        clickDisable = true;
		$('.char-buttons').fadeOut(300);
    }
});

$(document).on('click', '#create', function(e){
    // e.preventDefault();
    var firstname = $('#first_name').val();
    var lastname = $('#last_name').val();
    var birthdate = $('#birthdate').val();
    var BirthYear = Number(birthdate.substring(0,4))
    var BirthMonth = Number(birthdate.substring(6,7))
    var BirthDay = Number(birthdate.substring(8,10))

    if (!firstname || !lastname || hasWhiteSpace(firstname) || profList.includes(lastname) || profList.includes(firstname) || firstname.length < 3 || lastname.length < 3 || !birthdate || BirthYear < 1920 || BirthYear > 2005 || BirthMonth == 02 && BirthDay > 28 || BirthDay > 31 || BirthMonth == 04 && BirthDay > 30 || BirthMonth == 06 && BirthDay > 30 || BirthMonth == 09 && BirthDay > 30 || BirthMonth == 11 && BirthDay > 30 || BirthMonth == 01 && BirthDay > 31 || BirthMonth == 03 && BirthDay > 31 ||BirthMonth == 05 && BirthDay > 31 || BirthMonth == 08 && BirthDay > 31 || BirthMonth == 10 && BirthDay > 31 || BirthMonth == 12 && BirthDay > 31){
        // console.log("FIELDS REQUIRED")
        console.log(BirthYear, BirthMonth, BirthDay)
        $.post('https://zro-multicharacter/InvalidInformation', JSON.stringify({
            firstname: $('#first_name').val(),
            lastname: $('#last_name').val(),
            birthdate: $('#birthdate').val(),
            BirthYear: BirthYear,
            BirthMonth, BirthMonth, 
            BirthDay, BirthDay,
            gender: $('select[name=gender]').val(),
            cid: $(selectedChar).attr('id').replace('char-', ''),
        }));
    } else {   
        $.post('https://zro-multicharacter/createNewCharacter', JSON.stringify({
            firstname: $('#first_name').val(),
            lastname: $('#last_name').val(),
            birthdate: $('#birthdate').val(),
            gender: $('select[name=gender]').val(),
            cid: $(selectedChar).attr('id').replace('char-', ''),
        }));
        $(".container").fadeOut(150);
        $('.characters-list').css("filter", "none");
        $('.character-info').css("filter", "none");
        MultiCharacters.fadeOutDown('.character-register', '125%', 400);
        refreshCharacters()
    }
});

$(document).on('click', '#accept-delete', function(e){
    $.post('https://zro-multicharacter/removeCharacter', JSON.stringify({
        citizenid: $(selectedChar).data("citizenid"),
    }));
    $('.characters-list').css({"visibility":"hidden"});
    closedel();
    $('.character-info').css("display", "none");
    refreshCharacters(true);
    start();
});


$(document).on('click', '#cancel-delete', function(e){
    e.preventDefault();
    $('.characters-block').css("filter", "none");
    closedel();
});

function refreshCharacters(isDelete) {
    $('.characters-list').html('<div class="character" id="char-1" data-cid=""><span id="slot-icon" class="material-icons">person_add</span><span id="slot-name">Create a New Character<span id="cid"></span></span></div><div class="character" id="char-2" data-cid=""><span id="slot-icon" class="material-icons">person_add</span><span id="slot-name">Create a New Character<span id="cid"></span></span></div><div class="character" id="char-3" data-cid=""><span id="slot-icon" class="material-icons">person_add</span><span id="slot-name">Create a New Character<span id="cid"></span></span></div><div class="character" id="char-4" data-cid=""><span id="slot-icon" class="material-icons">person_add</span><span id="slot-name">Create a New Character<span id="cid"></span></span></div><div class="character" id="char-5" data-cid=""><span id="slot-icon" class="material-icons">person_add</span><span id="slot-name">Create a New Character<span id="cid"></span></span></div>')    
    setTimeout(function(){
        $(selectedChar).removeClass("char-selected");
        selectedChar = null;
        $("#delete").css({"display":"none"});
        $("#play").css({"display":"none"});
        if (isDelete) {
            $('.char-buttons').fadeOut(300);
        };
        MultiCharacters.resetAll();
        if (isDelete) {
            $('.char-selector').css({"visibility":"hidden"});
        };
        resetCharSelector()
    }, 100)
}

function closereg(){
    $('.characters-list').css("filter", "none")
    $('.character-info').css("filter", "none")
    $('.char-buttons').css("filter", "none")
    $('.char-buttons').css("pointer-events", "all")
    $('.characters-list').css("pointer-events", "all")
    $('.character-info').css("pointer-events", "all")
    MultiCharacters.fadeOutDown('.character-register', '125%', 400);
}

function closedel(){
    $('.characters-list').css("filter", "none")
    $('.character-info').css("filter", "none")
    $('.characters-block').css("filter", "none");
    $('.char-buttons').css("filter", "none")
    $('.char-buttons').css("pointer-events", "all")
    $('.characters-list').css("pointer-events", "all")
    $('.character-info').css("pointer-events", "all")
    document.querySelector('.character-delete').classList.remove('fade-in');
}

chatplay = function(){
    setTimeout(function(){
        // $('.char-buttons').css({"visibility":"hidden"}).animate({opacity:1.0},1000);
    
    }, 3000);
    $('.characters-list').css({"visibility":"visible"})
    $('.tooltipped').tooltip('close');
	
    var charData = $(selectedChar).data('cid');
    if (selectedChar !== null) {
        if (charData !== "") {
            $.post('https://zro-multicharacter/selectCharacter', JSON.stringify({
                cData: $(selectedChar).data('cData')
            }));
            setTimeout(function(){
                // MultiCharacters.fadeOutDown('.characters-list', "-40%", 400);
                // $('.characters-list').css({"visibility":"visible"}).animate({opacity:1.0}, 1000);
                document.getElementById("characters-list").style.visibility = "hidden";
                MultiCharacters.fadeOutDown('.character-info', "-40%", 400);
                $("#delete").css({"display":"none"});
                $("#play").css({"display":"none"});
                MultiCharacters.resetAll();
            }, 1500);
        } else {
            $('.characters-list').css("filter", "blur(2px)")
            $('.character-info').css("filter", "blur(2px)")
            $('.char-buttons').css("filter", "blur(2px)")
            $('.char-buttons').css("pointer-events", "none")
            $('.characters-list').css("pointer-events", "none")
            $('.character-info').css("pointer-events", "none")
            MultiCharacters.fadeInDown('.character-register', '25%', 400);
        }
    }
    // $('.char-selector').css({"visibility":"hidden"});
    resetCharSelector();
}

deletePlayer = function(){
    var charData = $(selectedChar).data('cid');
    if (selectedChar !== null) {
        if (charData !== "") {
            $('.char-buttons').css("filter", "blur(2px)")
            $('.characters-block').css("filter", "blur(2px)")
            document.querySelector('.character-delete').classList.add('fade-in');
            $('.characters-list').css("filter", "blur(2px)")
            $('.character-info').css("filter", "blur(2px)")
            $('.char-buttons').css("pointer-events", "none")
            $('.characters-list').css("pointer-events", "none")
            $('.character-info').css("pointer-events", "none");
        }
    }
}

MultiCharacters.fadeOutUp = function(element, time) {
    $(element).css({"display":"block"}).animate({top: "-80.5%",}, time, function(){
        $(element).css({"display":"none"});
    });
}

MultiCharacters.fadeOutDown = function(element, percent, time) {
    if (percent !== undefined) {
        $(element).css({"display":"flex"}).animate({top: percent,}, time, function(){
            $(element).css({"display":"none"});
        });
    } else {
        $(element).css({"display":"flex"}).animate({top: "103.5%",}, time, function(){
            $(element).css({"display":"none"});
        });
    }
}

MultiCharacters.fadeInDown = function(element, percent, time) {
    $(element).css({"display":"flex"}).animate({top: percent,}, time);
}

MultiCharacters.fadeInLeft = function(element, percent, time) {
    $(element).css({"display":"flex"}).animate({left: percent,}, time);
}

MultiCharacters.resetAll = function() {
    // document.getElementById("loading-circle").style.visibility = "hidden";
    // document.getElementById("characters-list").style.visibility = "hidden";
    $('.characters-list').css("top", "-40");
    $('.character-info').hide();
    $('.character-info').css("top", "-40");
    $('.mid-account').css({"display":"none"}).animate({right: -100+"vh",}, test && 1 || 2500); 
    $('.mid-characters').css({"display":"none"}).animate({left: -100+"vh",}, test && 1 || 2500);
    $('.welcomescreen').css("top", WelcomePercentage);
    $('.server-log').show();
    $('.server-log').css("top", "25%");
}

if (test) {
    start()
}

// Info Menu
// Get references to the buttons and the info menu
const infoButton = document.querySelector(".info-button");
const deleteButton = document.querySelector(".delete-button");
const playButton = document.querySelector(".play-button");
const infoMenu = document.getElementById("info-menu");

// Initial state: buttons are not disabled
let buttonsDisabled = false;

// Function to toggle buttons' disabled state
function toggleButtonsDisabled(disabled) {
  deleteButton.disabled = disabled;
  playButton.disabled = disabled;
}

// Add a click event listener to the info button
infoButton.addEventListener("click", function () {
    // Toggle the visibility of the info menu
    infoMenu.classList.toggle("hidden");
    if (infoMenu.classList.contains('hidden')) {
        console.log("Info menu is hidden!")
        infoButton.classList.remove("info-button-pressed")
    } else {
        console.log("Info menu is shown!")
        infoButton.classList.add("info-button-pressed")
    }
});

// Initially, hide the info menu
infoMenu.classList.add("hidden");