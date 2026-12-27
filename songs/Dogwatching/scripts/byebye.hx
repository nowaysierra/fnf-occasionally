function onCountdown(event) {
    if (event.swagCounter == 0)
        Conductor.songPosition += Conductor.crochet * 4;
    event.cancel();
}