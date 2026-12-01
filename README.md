# Zygarde UI

A UI library for Roblox executors. It has tabs, toggles, buttons, sliders, dropdowns, keybinds, textboxes, notifications, themes, configs and a player whitelist.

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

That is a full script. The library adds a Settings tab at the end by itself.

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
| Size | A UDim2, default `UDim2.fromOffset(660, 420)`. |
| Transparency | 0 is solid, higher is more see through. Default is 0. |
| Profile | Set to `false` to hide your avatar in the side bar. |
| Name | Name of the ScreenGui. |
| ConfigFolder | Folder used for configs. Default is the title. |
| OnWhitelistChanged | Function called with the list when the whitelist changes. |

## Tabs and sections

```lua
local Tab = Window:Tab("Combat", "swords")
Tab:Section("Auto Attack")
```

The second argument is an icon. Use a Lucide icon name from lucide.dev, like `"house"` or `"settings"`. A number also works if you have your own image id. If an icon can't load, the tab shows its first letter.

You can add things straight to a tab. `Tab:Section("Name")` only adds a heading, and everything added after it goes under it.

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
	Callback = function(state) end,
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
	Callback = function() end,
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

Full form: `Tab:NewSlider({ Title, Min, Max, Default, Increment, Decimals, Callback })`.

### Dropdown

```lua
Tab:Dropdown("Method", { "Closest", "Random" }, "Closest", function(choice)
	print(choice)
end)

Tab:MultiDropdown("Targets", { "Players", "NPCs", "Bosses" }, { "Players" }, function(list)
	print(table.concat(list, ", "))
end)
```

The multiple choice one stays open while you pick, and the callback gets a table of everything picked.

Full form: `Tab:NewDropdown({ Title, Data, Default, Multi, Callback })`.

### Keybind

```lua
Tab:Keybind("Panic key", Enum.KeyCode.P, function(key)
	print(key.Name)
end)
```

The callback runs when you press the key. Click the box in the UI to pick another key. In the full form, `Changed = function(key) end` runs when the key is rebound.

### Textbox

```lua
Tab:Textbox("Player name", "type a name", function(text)
	print(text)
end)
```

The callback runs when you press Enter or click away.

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
```

A multiple choice list of the players in the server. It updates when people join or leave. You usually don't need this, the whitelist in Settings is one already.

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

## Notifications

```lua
Window:Notify({
	Title = "Hello",
	Description = "This is a notification",
	Duration = 4,
	Icon = "bell",
})
```

Duration is in seconds. Icon is optional. Click a notification to close it.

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

## Settings tab

It is always the last tab. It has:

- Theme: pick a theme.
- Toggle UI key: change the key that shrinks the window.
- Whitelist: pick players your script should skip.
- Configuration: save and load your settings.

### Configs

Type a name and press Create config to save. Pick one in the list and press Load selected to load it. Overwrite and Delete are there too. Pick one in Autoload config and it loads by itself the next time the script runs.

Toggles, sliders, dropdowns, keybinds and textboxes are saved. Each one is saved under the tab name and its title, like `Combat/Auto Attack`. If two have the same title in the same tab, the second one gets a 2 after it. So don't rename titles after you made a config, or it won't find them.

You can pick the saved name yourself with `Flag`:

```lua
Tab:NewToggle({ Title = "Auto Attack", Flag = "AutoAttack", Callback = function(state) end })
```

Use `Flag = false` to leave one out of configs.

Configs are files in `ConfigFolder/configs`. Your executor needs file functions (`writefile`, `readfile`, `listfiles` and so on). If it doesn't have them, the config part of Settings shows a note instead.

### Whitelist

Pick players in the Settings tab. They stay picked after they leave, and they are saved in configs. In your script:

```lua
for _, player in ipairs(Players:GetPlayers()) do
	if player ~= Players.LocalPlayer and not Window:IsWhitelisted(player) then
		print("attack " .. player.Name)
	end
end
```

`Window:IsWhitelisted(player)` takes a player or a username. The match is by username.

Other whitelist functions:

```lua
Window:GetWhitelist()
Window:AddWhitelist("Name")
Window:RemoveWhitelist("Name")
Window:SetWhitelist({ "One", "Two" })
```

## Window functions

```lua
Window:SetTheme("Sakura")
Window:SetLogo(104097946734636)
Window:SetTitle("New title")
Window:Notify({ Title = "Hi", Description = "text" })
Window:Minimize(true)
Window:Toggle(false)
Window:SetState("hidden")
Window:SaveConfig("name")
Window:LoadConfig("name")
Window:DeleteConfig("name")
Window:ListConfigs()
Window:SetAutoload("name")
Window:GetAutoload()
Window:Destroy()
```

`SetState` takes `"open"`, `"box"` or `"hidden"`. The close button on the window hides everything on PC. On mobile it shrinks to the box so you can always open it again.

## Things to know

- You need an executor with `HttpGet`. Icons and the Lucide set are downloaded the first time they are used.
- Configs need file functions.
- The whitelist and everything else runs on your client, nothing is checked by the server.
- `example.lua` shows every component with its code. `example_simple.lua` is the short version.
