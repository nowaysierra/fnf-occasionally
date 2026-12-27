var colorShader;

function postCreate() {
    colorShader = new CustomShader("SHKColorize");
    colorShader.u_color = [0.341, 0.239, 0.392];
    colorShader.u_strength = 0.7;
    camGame.addShader(colorShader);
}