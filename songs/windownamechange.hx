function postCreate() {
    var songName = PlayState.SONG.meta.displayName;
    var artist = composers[songName];
    if (artist == null)
    artist = "placeholder";
    window.title = "FNF OCCASIONALLY | " + songName + " - " + artist;
}


function destroy() {
    window.title = "FNF OCCASIONALLY";
}

var composers = [
    "Spengy" => "Sierra",
    "Gooby" => "Sarri",
    "Rifts" => "NoWaySierra , Sarri",
    "Dogwatching" => "Sierra"
];
