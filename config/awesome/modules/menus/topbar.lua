local gears = require("gears")
local awful = require("awful")
local wibox = require("wibox")
local beautiful = require("beautiful")
local dpi = require("beautiful.xresources").apply_dpi
local settings = require("settings")

local jira_widget = require("awesome-wm-widgets.jira-widget.jira")
local github_prs_widget = require("awesome-wm-widgets.github-prs-widget")
local cpu_widget = require("awesome-wm-widgets.cpu-widget.cpu-widget")
local ram_widget = require("awesome-wm-widgets.ram-widget.ram-widget")
local fs_widget = require("awesome-wm-widgets.fs-widget.fs-widget")
local calendar_widget = require("awesome-wm-widgets.calendar-widget.calendar")
local battery_widget = require("awesome-wm-widgets.battery-widget.battery")
local volume_widget = require("awesome-wm-widgets.pactl-widget.volume")

local function topbar(s, modkey, modules, mypromptbox, myseparator, nextEmptyTag)
	local mytextclock = wibox.widget.textclock("%a %d %b  %R")
	local cwg = calendar_widget({
		placement = "top_right",
		start_sunday = true,
		radius = 8,
	})
	mytextclock:buttons(gears.table.join(awful.button({}, 1, function()
		cwg.toggle()
	end)))

	-- Application groups and the Misc fallback are defined in modules/tools/tagnames.lua.
	-- Buttons for taglist and taglist widget
	local taglist_buttons = gears.table.join(
		awful.button({}, 1, function(t)
			awful.tag.viewnext(t.screen)
		end),
		awful.button({}, 2),
		awful.button({}, 3, awful.tag.viewtoggle),
		awful.button({}, 4, function(t)
			awful.tag.viewnext(t.screen)
		end),
		awful.button({}, 5, function(t)
			awful.tag.viewprev(t.screen)
		end)
	)
	s.mytaglist = modules.widgets.taglist.new(s, taglist_buttons)

	-- Layoutbox widget and buttons
	s.mylayoutbox = awful.widget.layoutbox(s)
	s.mylayoutbox:buttons(gears.table.join(
		awful.button({}, 1, function()
			awful.layout.inc(1)
		end),
		awful.button({}, 2, function()
			awful.tag.togglemfpol()
		end),
		awful.button({}, 3, function()
			awful.layout.inc(-1)
		end),
		awful.button({}, 4, function()
			awful.layout.inc(1)
		end),
		awful.button({}, 5, function()
			awful.layout.inc(-1)
		end)
	))

	local tasklist_buttons = gears.table.join(
		awful.button({}, 1, function(c) end),
		awful.button({}, 2, function(c)
			-- c:kill()
		end),
		awful.button({}, 3, function(c)
			modules.menus.clientmenu(c)
		end),
		awful.button({}, 4, function()
			awful.client.focus.byidx(1)
		end),
		awful.button({}, 5, function()
			awful.client.focus.byidx(-1)
		end)
	)

	s.mytasklist = awful.widget.tasklist({
		screen = s,
		filter = awful.widget.tasklist.filter.currenttags,
		buttons = tasklist_buttons,
		layout = {
			spacing = beautiful.tasklist_spacing or dpi(8),
			layout = wibox.layout.flex.horizontal,
		},
		widget_template = {
			{
				id = "text_role",
				align = "center",
				widget = wibox.widget.textbox,
			},
			id = "background_role",
			widget = wibox.container.background,
		},
	})
	s.mytasklist:set_max_widget_size(dpi(200))

	s.wibar = awful
		.wibar({
			position = "top",
			screen = s,
			height = dpi(32),
			ontop = true,
			bg = beautiful.colors.black .. "DD",
		})
		:setup({
			{
				-- Left widgets
				layout = wibox.layout.fixed.horizontal,
				modules.widgets.menu_button,
				mypromptbox,
				s.mylayoutbox,
				s.mytaglist,
				nextEmptyTag,
			},
			{
				-- Center widgets
				layout = wibox.layout.align.horizontal,
				myseparator,
				s.mytasklist,
				myseparator,
			},
			{
				-- Right widgets
				layout = wibox.layout.fixed.horizontal,
				spacing = dpi(28),
				{
					-- Optional: work, VPN, media
					github_prs_widget({ reviewer = "ivermoka" }),
					jira_widget({ host = "https://tietobanktech.atlassian.net" }),
					modules.widgets.cos.widget,
					modules.widgets.player.widget,
					spacing = dpi(8),
					layout = wibox.layout.fixed.horizontal,
				},
				{
					-- System resources
					{
						wibox.widget.textbox("⚙️"),
						cpu_widget(settings.resources.cpu),
						spacing = dpi(8),
						layout = wibox.layout.fixed.horizontal,
					},
					{
						wibox.widget.textbox("🧮"),
						ram_widget(settings.resources.ram),
						spacing = dpi(4),
						layout = wibox.layout.fixed.horizontal,
					},
					{
						wibox.widget.textbox("💾"),
						fs_widget(settings.resources.filesystem),
						spacing = dpi(4),
						layout = wibox.layout.fixed.horizontal,
					},
					spacing = dpi(20),
					layout = wibox.layout.fixed.horizontal,
				},
				{
					-- System controls
					volume_widget({
						widget_type = "arc",
					}),
					modules.widgets.bluetooth.widget,
					modules.widgets.wifi.widget,
					battery_widget(),
					spacing = dpi(20),
					layout = wibox.layout.fixed.horizontal,
				},
				{
					-- Tray and clock
					modules.widgets.tray.widget,
					{
						mytextclock,
						right = dpi(12),
						widget = wibox.container.margin,
					},
					spacing = dpi(8),
					layout = wibox.layout.fixed.horizontal,
				},
			},
			layout = wibox.layout.align.horizontal,
		})
end

return topbar
