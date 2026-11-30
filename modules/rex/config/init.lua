require "utils/floating_term"
require "utils/send_text"
require "scratchspace"
require "sessionizer"
require "smart_splits"
require "keybindings"

rex.set("resume.trust.nvim", {
  command = { "nvim", "-S", rex.match.under("~/.local/state/nvf/sessions") },
})

rex.set("resume.trust.lazygit", { command = { "lazygit" } })

rex.set("resume.trust.sofka", {
  command = { "sofka", rex.match.id },
  flags = { ["-A"] = "keep", ["--context"] = { "keep", values = 1 } },
})

rex.set("resume.trust.sofka-home", {
  command = { "sofka" },
  flags = { ["-A"] = "keep", ["--context"] = { "keep", values = 1 } },
})
