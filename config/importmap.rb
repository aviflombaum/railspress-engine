# RailsPress Engine Importmap Configuration
#
# This file is automatically loaded by host applications using importmap-rails.
#
# Usage in host app (add to app/javascript/application.js):
#
#   import "railspress"
#
# This auto-registers all RailsPress Stimulus controllers.

# Lexxy rich text editor (hard dependency — auto-pinned so host apps don't need to)
pin "lexxy", to: "lexxy.js", preload: false

# Stimulus is provided by stimulus-rails and served through the host asset pipeline.
pin "@hotwired/stimulus", to: "stimulus.min.js"

# Turbo for Turbo Frames support
pin "@hotwired/turbo-rails", to: "turbo.min.js"

# Main entry point - auto-registers all controllers
pin "railspress", to: "railspress/index.js", preload: false

# Individual controllers (for advanced use cases)
pin_all_from Railspress::Engine.root.join("app/javascript/railspress/controllers"),
             under: "railspress/controllers",
             to: "railspress/controllers",
             preload: false
