const center_x = 117.3;
const center_y = 172.8;
const scale_x = 0.02072;
const scale_y = 0.0205;
let body = document.querySelector("body");
let map = document.querySelector("#map");

function customIcon(icon){
	return L.icon({
		iconUrl: `blips/${icon}.png`,
		iconSize:     [40, 41],
		iconAnchor:   [35, 36], 
		popupAnchor:  [-15, -35]
	});
}

var XCoord = 32.61;
var YCoord = 1453.8;
let Markers = [];

CUSTOM_CRS = L.extend({}, L.CRS.Simple, {
    projection: L.Projection.LonLat,
    scale: function(zoom) {

        return Math.pow(2, zoom);
    },
    zoom: function(sc) {

        return Math.log(sc) / 0.6931471805599453;
    },
    distance: function(pos1, pos2) {
        var x_difference = pos2.lng - pos1.lng;
        var y_difference = pos2.lat - pos1.lat;
        return Math.sqrt(x_difference * x_difference + y_difference * y_difference);
    },
    transformation: new L.Transformation(scale_x, center_x, -scale_y, center_y),
    infinite: true
});

var mymap = null;
var layersControl = null;
var AtlasStyle = null;

function InitializeMap(mapPoints) {
    AtlasStyle = L.tileLayer('mapStyles/styleAtlas/{z}/{x}/{y}.jpg', {minZoom: 0,maxZoom: 5,noWrap: true,continuousWorld: false,attribution: 'Online map GTA V',id: 'styleAtlas map',});

    mymap = L.map('map', {
        crs: CUSTOM_CRS,
        minZoom: 3,
        maxZoom: 5,
        Zoom: 5,
        maxNativeZoom: 5,
        preferCanvas: true,
        layers: [AtlasStyle],
        center: [0, 0],
        zoom: 3,
        // maxBounds: L.latLngBounds(L.latLng(-90, -180), L.latLng(90, 180)),
        maxBoundsViscosity: 1.0
    });
    
    map = document.querySelector("#map");
    
    SpawnPointsGroup = L.layerGroup();

    Icons = {
        "SpawnPoints": SpawnPointsGroup,
    };

    layersControl = L.control.layers({"Atlas": AtlasStyle}, Icons).addTo(mymap);

    mapPoints.forEach(point => {
        if (point.posX && point.posY && point.label && point.location) {
            CreateMapMarkerForCoord(point.posX, point.posY, point.label, point.location, point.iconOverwrite || null);
        };
    });

    AllMapMarkersCreated();
};

function SpawnAtLocation(location, label) {
    // Post to Script //
    $.post('https://zro-spawn/spawnAtLocation', JSON.stringify({location: location, label: label}));
};

function SetActiveLocation(pointX, pointY, label, location) {
    // Get the spawn button container element
    var spawnButtonContainer = document.querySelector(".spawnButtonContainer");
  
    // Clear any existing content inside the container
    spawnButtonContainer.innerHTML = "";
  
    // Create the button element
    var spawnButton = document.createElement("button");
    spawnButton.classList.add("spawn-button");
    spawnButton.innerHTML = "Spawn at " + label;
  
    // Set the desired button styles
    // spawnButton.style.backgroundColor = "blue";
    // spawnButton.style.color = "white";
    // Add any additional styling as needed
  
    // Add an event listener to handle the button click
    spawnButton.addEventListener("click", function (event) {
      // Handle the button click event here
      // You can perform the spawn action or trigger any other logic
      SpawnAtLocation(location, label);
    });
  
    // Append the button to the spawn button container
    spawnButtonContainer.appendChild(spawnButton);
}

function CreateMapMarkerForCoord(pointX, pointY, label, location, iconOverwrite) {
    let NewMarker = L.marker([pointY, pointX], {icon: customIcon(iconOverwrite || 1)}).addTo(Icons["SpawnPoints"]).bindPopup(label);
    Markers.push(NewMarker);
    NewMarker.on("click", function(event) {
        ActiveMarker = event;
        SetActiveLocation(pointX, pointY, label, location);
    });
};

function ShowUI() {
    body.style.backgroundColor = "var(---bg-grey)";
    body.style.display = "block"
    map.style.display = "block";
    mymap.invalidateSize()
}

function AllMapMarkersCreated() {
    // Executes after every map marker is made.
    PopulateMapMarkers();
    ShowUI();
}

function PopulateMapMarkers() {
    SpawnPointsGroup.addTo(mymap);
};

function RemoveMapMarkers() {
    Markers.forEach(marker => {
        mymap.removeLayer(marker);
    });
};

window.onload = ('message', (e) => {
    window.addEventListener('message', (event) => {
        if (event.data.action === 'setupMap') {
            let mapPoints = event.data.points;
            InitializeMap(mapPoints);
        };
        if (event.data.action === "clearMap") {
            RemoveMapMarkers();
            Markers = [];
            body.style.backgroundColor = "transparent";
            map = document.querySelector("#map");
            spawnButtonContainer = document.querySelector('.spawnButtonContainer')
            spawnButtonContainer.innerHTML = "";
            map.style.display = "none";
            mymap?.remove();
            setTimeout(() => {
                mymap = null;
            }, 1500);
        };
    });
});