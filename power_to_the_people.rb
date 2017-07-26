require 'watir'
#require 'watir-scroll'
require 'headless'

arg1 = ARGV.shift
arg2 = ARGV.shift
arg3 = ARGV.shift

raise "Error: Missing Username, Password or Group URL" unless arg1 && arg2 && arg3
raise "Error: Too many arguments" unless ARGV.empty?

p "Username: " + arg1
p "Pass: Hidden"
p "Group URL: " + arg3

#headless = Headless.new
#headless.start

Watir.default_timeout = 10
profile = Selenium::WebDriver::Firefox::Profile.new
profile.add_extension("../_firefoxAddons/Adblock_Plus_v2.8.2.xpi")
browser = Watir::Browser.new :firefox, :profile => profile
browser.goto("http://www.facebook.com/")
mail = browser.input(:id => "email")
pass = browser.input(:id => "pass")
login = browser.input(:data_testid => "royal_login_button")
login.wait_until_present
mail.send_keys arg1
pass.send_keys arg2
sleep(rand)
login.click
sleep(3)
browser.goto(arg3)
sleep(rand)
checkCount = 0
loop do
  sleep(3)
  ajaxbutton = browser.a(:class => "pam uiBoxLightblue uiMorePagerPrimary")

  begin
    while ajaxbutton.visible?
      ajaxbutton.when_present(timeout = 5).click
      sleep(3)
      ajaxbutton = ""
      ajaxbutton = browser.a(:class => "pam uiBoxLightblue uiMorePagerPrimary")
    end
  rescue Exception => e
  end
  currentAdminCount = 0
  browser.buttons(:aria_label => "Member Settings").drop(checkCount).each do |adminbutton|
    begin
      adminbutton.click
      checkCount += 1
      p checkCount.to_s
    rescue
      currentAdminCount = 0
      retry
    end
    oldAdminCount = currentAdminCount
    currentAdminCount = 0
    browser.spans(:text => "Make Admin").each do |adminspan|
      currentAdminCount += 1
    end
    if oldAdminCount != currentAdminCount
      browser.spans(:text => "Make Admin").last.click
      sleep(1)
      browser.button(:name => "make_admin").click
      oldAdminCount = 0
      currentAdminCount = 0
      sleep(3)
      p "Added an Admin"
      break
    end
    #adminbutton.scroll.to :center #BUGGY
    sleep(0.5)
  end
end
browser.close
#headless.destroy
