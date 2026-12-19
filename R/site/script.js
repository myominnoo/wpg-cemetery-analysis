// Adds a copy button to each code block. No other scripts are used.
document.querySelectorAll("pre").forEach(function (block) {
  var button = document.createElement("button");
  button.className = "copy";
  button.textContent = "Copy";
  button.onclick = function () {
    navigator.clipboard.writeText(block.innerText);
    button.textContent = "Copied";
    setTimeout(function () { button.textContent = "Copy"; }, 1500);
  };
  block.before(button);
});
