const { Plugin, Theme } = require("@opencode/plugin/gui")

const atlas = {
  name: "ATLAS",
  id: "atlas",
  light: {
    palette: {
      neutral: "#f2f2f2",
      ink: "#121212",
      primary: "#c44d05",
      success: "#555555",
      warning: "#c44d05",
      error: "#b33f00",
      info: "#555555",
    },
    overrides: { "syntax-keyword": "#c44d05" },
  },
  dark: {
    palette: {
      neutral: "#121212",
      ink: "#ffffff",
      primary: "#ff6507",
      success: "#c0c0c0",
      warning: "#ff6507",
      error: "#ff6507",
      info: "#999999",
    },
    overrides: { "syntax-keyword": "#ff6507" },
  },
}

exports.default = Plugin.define({
  setup(ctx) {
    ctx.add(Theme, atlas)
  },
})
