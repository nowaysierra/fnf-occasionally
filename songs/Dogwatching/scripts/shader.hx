var colorShader;

function postCreate() {
    colorShader = new CustomShader("SHKColorize");
    colorShader.u_color = [0.282, 0.392, 0.239];
    colorShader.u_strength = 0.7;
    camGame.addShader(colorShader);
}