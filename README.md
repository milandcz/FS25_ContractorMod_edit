MY UPDATE
-------------
30-NOV-2026 - v0.4.0.0

Wages (MZDY): all work is free - every AI wage charge (MoneyType.AI, covering the vanilla hired worker as well as work driven by CoursePlay/AutoDrive/FollowMe) is suppressed and AIJob costs are disabled. A monthly salary is paid to every worker except the player character #1, based on the contract type: short-term 1-3 months at 4 000/month, long-term 1-2 years (12-24 months) at 3 000/month, indefinite at 2 000/month (a month = environment daysPerPeriod days, salaries are paid on each month change, also after sleeping through several months). Hiring a worker now opens a dialog to choose the contract type and its length, with the monthly salary shown for each option. Firing a short/long-term worker early pays out the remaining months of the contract immediately; firing an indefinite worker starts a 2-month notice period (the worker keeps working and is paid until it ends, clicking fire again cancels the notice). The ContractorMod tab has a new Contract column (type, remaining/total months or remaining notice, salary) and the fire confirmation shows the payout/notice info. Contract data and the last paid month are stored in ContractorMod.xml in the savegame folder.

29-NOV-2026 - v0.3.0.0

New savegames start with a single worker: the player character (#1), which cannot be fired (its Fire button is hidden and firing it is refused). ContractorMod.xml now defines a pool of 10 characters (Ivan and Julia added, numWorkers default is 1); in-game hiring picks a random not-yet-used character from this xml pool - each character at most once - keeping its xml name. Firing a worker now asks for confirmation (Yes/No dialog) first. Fixed on FS25: modSettings dir resolution (getUserProfileAppPath()/modSettings/<modName>) and ContractorMod.xml copy/read paths (a double slash broke reading the file from the mod zip), so the xml defaults and the hiring pool load correctly.

24-NOV-2026 - v0.2.1.0

Fixed interrupting assigned work when leaving a vehicle driven by a worker as AutoDrive/CoursePlay/FollowMe/classic AI jobs are stopped. The ContractorMod tab now shows the state only for the system that is actually driving and the remaining time for CP and AD.

23-NOV-2026 - v0.2.0

Added a ContractorMod tab to the in-game menu (Esc/Enter during a running game) for real-time worker management: hire (max 10 workers, a newly hired worker spawns next to the active character), fire (blocked while the worker is in a vehicle), rename, switch to a worker, and a per-worker table with location (coordinates or vehicle name), state (CoursePlay course / AutoDrive task / AI job / driving / on foot) and remaining time.

20-NOV-2026 - v0.1.0

Fixed trigger detection for individual characters. Triggers are now detected only for the active character.


ORIGINAL TEXT
-------------
This mod enable simulating a defined number of characters you control one by one during a solo game.

By default, a new savegame starts with 1 character (the player character). Up to 10 characters can be hired in-game; they are picked randomly from the pool of 10 characters defined in ContractorMod.xml.
At first loading of a map, they are located at the Career starting point.
When saving the game, characters location and vehicle is saved so they will be restored when next loading the game.
So you will be able to continue your game exactly as you left it.

Default keys to switch between characters are:
- NEXT    : Tab
- PREVIOUS: Shift + Tab
They can be changed but by default they replaced the standard switch between vehicles since it's disable.

This mod is compatible with CoursePlay and FollowMe mods.
So, for example, when using FollowMe, one character will be the Leader and another one the Follower.
Characters can be seen on the minimap when activating default category (the last one represented by a house) in the map overview screen and you can also deactivate/activate characters from this view.

Name, gender, color, body, hair, accessories, the pool of characters and the initial number of workers (numWorkers) can be changed in ContractorMod.xml located in the modSettings directory (the file is copied there from the mod on first start) for new games.
Once a game has been saved, the active workers can be changed in ContractorMod.xml file present in the related savegame folder.
TO IMPLEMENT: ContractorMod.xml file also contains configuration for passengers for mods vehicles. You can add your own mods here.


IN-GAME SETTINGS TAB
---------------------
The in-game menu (Esc/Enter during a running game) has a ContractorMod tab where the number of workers can be changed in real time (min 1, max 10): hire and fire workers, rename them, see their location (coordinates or vehicle), state (CoursePlay course / AutoDrive task / AI job / driving / on foot), remaining time, and switch to them or fire them. A hired worker spawns next to the active character; a worker inside a vehicle cannot be fired. Firing asks for confirmation first, and worker #1 (the player character) cannot be fired at all. Hired workers are random unused characters from the ContractorMod.xml pool and keep their xml names.
