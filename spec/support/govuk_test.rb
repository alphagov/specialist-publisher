GovukTest.configure

# Chrome 158 rejects `Storage.clearDataForOrigin` with a wildcard origin, which
# Capybara uses when resetting sessions. Until Capybara is fixed, clear cookies
# and storage for the current server origin instead.
module ClearStorageWithoutWildcardOrigin
private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    types = params[:storageTypes].to_s.split(",")
    super("Network.clearBrowserCookies") if types.delete("cookies")

    origin = Capybara.current_session.server&.base_url
    return unless origin && types.any?

    super(cmd, params.merge(origin:, storageTypes: types.join(",")))
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ClearStorageWithoutWildcardOrigin)
