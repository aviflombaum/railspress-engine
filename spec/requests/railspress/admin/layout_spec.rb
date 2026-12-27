require "rails_helper"

RSpec.describe "Railspress admin layout", type: :request do
  context "when the host app uses a nonce-based Content Security Policy" do
    before do
      # Rails reads the CSP settings into env_config once at boot.
      policy = ActionDispatch::ContentSecurityPolicy.new { |p| p.script_src :self }
      allow(Rails.application).to receive(:env_config).and_return(
        Rails.application.env_config.merge(
          "action_dispatch.content_security_policy" => policy,
          "action_dispatch.content_security_policy_nonce_generator" => ->(_request) { "test-nonce" },
          "action_dispatch.content_security_policy_nonce_directives" => %w[script-src]
        )
      )
    end

    it "adds the nonce to the inline script that imports railspress" do
      get railspress.admin_root_path

      expect(response.headers["Content-Security-Policy"]).to include("'nonce-test-nonce'")
      expect(response.body).to include(%(<script type="module" nonce="test-nonce">import "railspress"</script>))
    end
  end
end
