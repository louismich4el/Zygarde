# Zygarde UI

A UI library. It has tabs, toggles, buttons, sliders, dropdowns, keybinds, textboxes, notifications, themes, configs and a player whitelist.

```lua
local Library = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/louismich4el/Zygarde/refs/heads/main/main.lua"))()
```

## Quick start

```lua
local Library = loadstring(game:HttpGetAsync("https://raw.githubusercontent.com/louismich4el/Zygarde/refs/heads/main/main.lua"))()

local Window = Library.new("My Hub")
local Tab = Window:Tab("Main", "house")

Tab:Toggle("Auto Attack", false, function(state)
	print(state)
end)

Tab:Slider("Distance", 5, 50, 15, function(value)
	print(value)
end)

Tab:Button("Say hi", function()
	print("hi")
end)
```
A Settings tab is added at the end by itself.

Press LeftControl to shrink the window into a small logo box. Press it again, or click the box, to open the window.

## Making the window

You can pass just a name, `Library.new("My Hub")`, or a table:

```lua
local Window = Library.new({
	Title = "Zygarde",
	Description = "script hub",
	Logo = 104097946734636,
	Keybind = Enum.KeyCode.LeftControl,
	Theme = "Zygarde",
})
```

| Option | What it does |
| --- | --- |
| Title | Name shown at the top. |
| Description | Small text under the name. |
| Logo | Any Roblox image asset id, like `104097946734636`. |
| Keybind | Key that shrinks and opens the window. Default is LeftControl. |
| Theme | A theme name, or your own colors (see Themes). Default is Zygarde. |
| Size | A UDim2, default `UDim2.fromOffset(660, 420)`. On a phone the default is `560, 340`. |
| Scale | Makes the whole window bigger or smaller. Default is 1. |
| AutoScale | Set to `false` to turn off the automatic fit for small screens. |
| Transparency | 0 is solid, higher is more see through. Default is 0. |
| Profile | Set to `false` to hide your avatar in the side bar. |
| Name | Name of the ScreenGui. |
| ConfigFolder | Folder used for configs. Default is the title. |
| OnWhitelistChanged | Function called with the list when the whitelist changes. |
| Dashboard | Set to `true` to add a Dashboard tab as the first tab (see Dashboard). |
| Anonymous | Set to `true` to start with anonymous mode on (see Anonymous mode). |

## Tabs and sections

```lua
local Tab = Window:Tab("Combat", "swords", "auto attack and whitelist")
local Section = Tab:Section("Auto Attack")

Section:Toggle("Auto Attack", false, function(state)
	print(state)
end)
```

The arguments are the tab name, an icon, and optional text that shows under the name at the top of the page.

For the icon, use a Lucide icon name from lucide.dev, like `"house"` or `"swords"`. A number also works if you have your own image id. If an icon can't load, the tab shows its first letter.

You can add things straight to a tab, or to a section. `Tab:Section("Name")` adds a heading and gives you back a section. Anything you add to the section stays under that heading. Anything you add to the tab goes under the newest heading.

## Adding things

Each one has a short form and a full form. The full form lets you set more options.

### Toggle

```lua
Tab:Toggle("Auto Attack", false, function(state)
	print(state)
end)

Tab:NewToggle({
	Title = "Auto Attack",
	Description = "optional text",
	Default = false,
	Callback = function(state)
		print(state)
	end,
})
```

### Button

```lua
Tab:Button("Teleport", function()
	print("clicked")
end)

Tab:NewButton({
	Title = "Teleport",
	Description = "optional text",
	Style = "Solid",
	Callback = function()
		print("clicked")
	end,
})
```

Style can be left out, or `"Solid"` or `"Danger"`.

### Slider

```lua
Tab:Slider("Distance", 5, 50, 15, function(value)
	print(value)
end)

Tab:Slider("Delay", 0, 2, 0.25, function(value)
	print(value)
end, 0.05)
```

The arguments are title, min, max, default, callback, and an optional step. The step is how much it moves, so `0.05` gives you decimals. You can also click the number and type a value.

Full form:

```lua
Tab:NewSlider({
	Title = "Delay",
	Min = 0,
	Max = 2,
	Default = 0.25,
	Increment = 0.05,
	Callback = function(value)
		print(value)
	end,
})
```

You can use `Decimals = 2` instead of `Increment` if you only care about how many decimals it shows.

### Dropdown

```lua
Tab:Dropdown("Method", { "Teleport", "Locker", "Auto" }, "Auto", function(choice)
	print(choice)
end)
```

Full form:

```lua
Tab:NewDropdown({
	Title = "Method",
	Data = { "Teleport", "Locker", "Auto" },
	Default = "Auto",
	Callback = function(choice)
		print(choice)
	end,
})
```

### Multiple choice dropdown

```lua
Tab:MultiDropdown("Targets", { "Players", "NPCs", "Bosses" }, { "Players" }, function(list)
	print(table.concat(list, ", "))
end)
```

Full form: the same as a dropdown with `Multi = true` and a table for `Default`.

It stays open while you pick. The callback gets a table of everything picked. `:Get()` gives you the same table, and `:Set({ "NPCs" })` picks things from code.

### Keybind

```lua
Tab:Keybind("Panic key", Enum.KeyCode.P, function(key)
	print(key.Name)
end)
```

The callback runs when you press the key. Click the box in the UI to pick another key.

Full form:

```lua
Tab:NewKeybind({
	Title = "Panic key",
	Description = "optional text",
	Default = Enum.KeyCode.P,
	Callback = function(key)
		print("pressed " .. key.Name)
	end,
	Changed = function(key)
		print("rebound to " .. key.Name)
	end,
})
```

`Changed` runs when you pick a new key.

### Textbox

```lua
Tab:Textbox("Player name", "type a name", function(text)
	print(text)
end)
```

The callback runs when you press Enter or click away.

Full form: `Tab:NewTextbox({ Title, Description, Placeholder, Default, ClearOnFocus, Callback })`.

### Label

```lua
local label = Tab:Label("some text")
label:Set("new text")
```

### Player list

```lua
local list = Tab:PlayerList("Pick players", function(names)
	print(table.concat(names, ", "))
end)

print(list:Has("SomeName"))
```

A multiple choice list of the players in the server. It updates when people join or leave, and the players you pick stay picked after they leave. The callback gets a table of names. It also has `:Get()`, `:Set({ "A", "B" })`, `:Add("Name")` and `:Remove("Name")`. You usually don't need one, because the whitelist in Settings is already one.

## Changing things from code

Everything you add gives you back an object:

```lua
local toggle = Tab:Toggle("Auto Attack", false, function(state) end)

toggle:Set(true)
print(toggle:Get())
toggle:Set(true, true)
```

The second `true` means don't run the callback. This works the same on sliders, dropdowns, keybinds and textboxes. Dropdowns also have `:Refresh({ "New", "List" })`.

A toggle, slider or dropdown that has a default runs its callback once when it is created.

## Dashboard

A tab with a welcome message, the date and time, and live numbers about you and the server.

```lua
local Window = Library.new({ Title = "My Hub", Dashboard = true })
```

Or add it yourself, in the order you want it:

```lua
local Dashboard = Window:Dashboard()
```

It shows:

- A greeting with your name that changes with the time of day, a big clock with seconds, and the date.
- Ping and FPS as two bars. A fuller bar is better, and the number turns green, yellow or red.
- A Server card with players (out of the maximum), server uptime, and region.
- A You card with how long your script has been running (session), your account age, and your device (PC, Mobile, Console or VR).

Region is the country Roblox has for you, like `RU`. It is not the location of the server.

The numbers update twice a second while the tab is open. The colon in the clock blinks, and the little icon next to the greeting changes with the time of day.

The clock uses the time zone your computer reports. If it shows the wrong hour, for example UTC instead of your own time, give it your offset from UTC in hours:

```lua
local Window = Library.new({ Title = "My Hub", Dashboard = { UTCOffset = 7 } })
```

or `Window:Dashboard({ UTCOffset = 7 })`. `Window:Dashboard()` gives you back the tab, so you can add toggles and buttons under the cards like on any other tab. The time uses your own computer's time zone.

## Anonymous mode

Turn on Anonymous mode in the Settings tab and your own username is shown as stars, like `*********`, everywhere the UI shows it. That is the greeting on the Dashboard and the name when you hover your avatar. It is saved in configs.

```lua
Window:SetAnonymous(true)
print(Window:IsAnonymous())
print(Window:GetDisplayName())
print(Window:GetUsername())
```

`GetDisplayName` and `GetUsername` give back your name, or stars when anonymous mode is on. Use them if your own script shows your name somewhere. Only your name is hidden, your avatar picture stays.

## Whitelist

The whitelist is a list of players your script should leave alone. For example, you can make auto attack skip your friends.

**1. Pick players in the UI**

- Open the Settings tab. It is the last icon in the side bar.
- Find the Whitelist section. It is right above Configuration.
- Open "Whitelisted players" and tap one or more players.
- Press **Clear whitelist** to remove everyone at once.

The list shows everyone in the server and updates when people join or leave. Players stay picked after they leave. The whitelist is saved in your configs, so autoload brings it back.

**2. Check it in your script**

```lua
local Players = game:GetService("Players")

for _, player in ipairs(Players:GetPlayers()) do
	if player ~= Players.LocalPlayer and not Window:IsWhitelisted(player) then
		print("attack " .. player.Name)
	end
end
```

`Window:IsWhitelisted(player)` is true when you picked that player. It takes a player or a username. The match is by username. `Window:Whitelisted(player)` does the same thing.

You can write `~=` to mean "is not". `player ~= Players.LocalPlayer` means "not me", and `not Window:IsWhitelisted(player)` means "not on the list".

**3. Change it from code (optional)**

```lua
Window:GetWhitelist()
Window:AddWhitelist("Name")
Window:RemoveWhitelist("Name")
Window:SetWhitelist({ "One", "Two" })
Window:ClearWhitelist()
```

`AddWhitelist` works for players who are not in the server yet.

To run something when the list changes:

```lua
local Window = Library.new({
	Title = "My Hub",
	OnWhitelistChanged = function(list)
		print(table.concat(list, ", "))
	end,
})
```

## Notifications

```lua
Window:Notify({
	Title = "Hello",
	Description = "This is a notification",
	Duration = 4,
})
```

Duration is in seconds. Click a notification to close it.

If your window has a `Logo`, it shows on every notification as the icon. If there is no logo, there is no icon. You can set `Icon` on a notification to use a different one. Leaving `Icon` out, or setting `Icon = ""`, uses the window logo. `Icon = false` shows no icon at all.

To close one early, keep what `Notify` gives you back:

```lua
local note = Window:Notify({ Title = "Working", Description = "please wait", Duration = 30 })
note.Close()
```

## Themes

Themes: Zygarde, Cyberware, Sakura, Crimson, Aurora, Ocean, Midnight, Sunset, Purple, Blue, Gold, Mono.

```lua
Window:SetTheme("Sakura")
```

You can also pick one in the Settings tab. Your own colors:

```lua
Library.new({
	Theme = {
		Tint = Color3.fromRGB(20, 20, 40),
		AccentA = Color3.fromRGB(0, 200, 255),
		AccentB = Color3.fromRGB(255, 0, 200),
	},
})
```

Tint is the dark background color. AccentA and AccentB are the two gradient colors.

You can also set `Text` (the main text color) and `SubText` (the smaller, dimmer text). If you leave them out they are picked for you.

## Settings tab

It is always the last tab. It has:

- Theme: pick a theme.
- Toggle UI key: change the key that shrinks the window.
- Anonymous mode: show your username as stars.
- Whitelist: pick players your script should skip.
- Configuration: save and load your settings.

### Configs

Type a name and press Create config to save. Pick one in the list and press Load selected to load it. Overwrite and Delete are there too. Pick one in Autoload config and it loads by itself the next time the script runs.

Toggles, sliders, dropdowns, keybinds and textboxes are saved. Each one is saved under the tab name and its title, like `Combat/Auto Attack`. If two have the same title in the same tab, the second one gets a 2 after it. So don't rename titles after you made a config, or it won't find them.

You can pick the saved name yourself with `Flag`:

```lua
Tab:NewToggle({
	Title = "Auto Attack",
	Flag = "AutoAttack",
	Callback = function(state) end,
})
```

Use `Flag = false` to leave one out of configs.

Configs are files in `ConfigFolder/configs`. Your executor needs file functions (`writefile`, `readfile`, `listfiles` and so on). If it doesn't have them, the config part of Settings shows a note instead.

## Phones and tablets

The library checks for a phone (touch only, or a small screen). On a phone it uses a smaller window, 560 by 340. On any device it shrinks the window to fit if the screen is still too small, and it does this again when you rotate the phone. Use `Scale = 1.2` to make everything bigger, or `AutoScale = false` to turn the automatic fit off.

A few things work differently on touch. The close button shrinks the window into the logo box instead of hiding it. Sliders stop the page from scrolling while you drag them. Keybinds can't be used because there is no keyboard. The names that show when you hover a side bar icon don't show.

## Window functions

```lua
Window:SetTheme("Sakura")
Window:GetTheme()
Window:SetLogo(104097946734636)
Window:SetTitle("New title")
Window:Notify({ Title = "Hi", Description = "text" })
Window:Dashboard()
Window:SetAnonymous(true)
Window:IsAnonymous()
Window:GetDisplayName()
Window:GetUsername()
Window:Minimize(true)
Window:Toggle(false)
Window:SetState("hidden")
Window:SaveConfig("name")
Window:LoadConfig("name")
Window:DeleteConfig("name")
Window:ListConfigs()
Window:SetAutoload("name")
Window:GetAutoload()
Window:LoadAutoConfig()
Window:Destroy()
```

`SetState` takes `"open"`, `"box"` or `"hidden"`. The close button on the window hides everything on PC. On mobile it shrinks to the box so you can always open it again.
