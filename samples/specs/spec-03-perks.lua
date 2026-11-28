--
-- The Perks section defines perks in groups of their respective attributes.
--
-- When you save the spec with default options, it will only contain purchased perks.
-- You can enable the option to save all perks even with level zero.
--
-- Perks are identified by the game names (gamedataNewPerkType), because the in-game
-- names depend on the game language. When the spec is saved by the mod, each perk entry
-- has a comment with the max level, the attribute requirement and the in-game name.
--
-- In the Balanced Mode the perks are checked against the attribute requirements,
-- the required perks (that must be maxed out first) and the available Perk Points.
-- Relic perks are paid with Relic Points, the milestone relic perks cost 3 points.
--
return {
	Character = {
		Perks = {
			Body = {
				Body_Central_Milestone_1 = 0, -- Max: 1 / Rookie: Body 4 / Slow health regeneration in combat
				Body_Central_Perk_1_1 = 0, -- Max: 1 / Rookie: Body 4 / Boost regeneration when sprinting
				Body_Central_Perk_1_2 = 0, -- Max: 1 / Rookie: Body 4 / Regeneration stronger on lower health
				Body_Central_Perk_1_3 = 0, -- Max: 1 / Rookie: Body 4 / Health regeneration is stronger for each close enemy
				Body_Central_Perk_1_4 = 0, -- Max: 1 / Rookie: Body 4 / Using healing item or cyberware increase mitigation chance and strength by 10% for short duration
				Body_Right_Milestone_1 = 0, -- Max: 1 / Rookie: Body 4 / Vehicle Rigid Body
				Body_Left_Milestone_2 = 0, -- Max: 2 / Adept: Body 9 / Follow Through
				Body_Left_Perk_2_1 = 0, -- Max: 1 / Adept: Body 9 / Your spread is now improved by 25% during movement
				Body_Left_Perk_2_3 = 0, -- Max: 1 / Adept: Body 9 / When out of stamina increase mitigation chance by 10% and mitigation strength by 20%
				Body_Left_Perk_2_4 = 0, -- Max: 1 / Adept: Body 9 / Remove movement penalties for LMGs and Shotguns
				Body_Right_Milestone_2 = 0, -- Max: 2 / Adept: Body 9 / Body Slam
				Body_Right_Perk_2_1 = 0, -- Max: 1 / Adept: Body 9 / Power Block
				Body_Right_Perk_2_2 = 0, -- Max: 1 / Adept: Body 9 / Kinetic Block
				Body_Right_Perk_2_3 = 0, -- Max: 1 / Adept: Body 9 / Power Push
				Body_Right_Perk_2_4 = 0, -- Max: 1 / Adept: Body 9 / Power Blows
				Body_Left_Milestone_3 = 0, -- Max: 3 / Expert: Body 15 / Dismember Execute
				Body_Left_Perk_3_1 = 0, -- Max: 1 / Expert: Body 15 / Battle High
				Body_Left_Perk_3_2 = 0, -- Max: 1 / Expert: Body 15 / Heavy Shots
				Body_Left_Perk_3_3 = 0, -- Max: 1 / Expert: Body 15 / Sow Terror
				Body_Left_Perk_3_4 = 0, -- Max: 1 / Expert: Body 15 / Up Close and Personal
				Body_Inbetween_Left_3 = 0, -- Max: 1 / Expert: Body 15 / Bloodlust
				Body_Central_Milestone_3 = 0, -- Max: 3 / Expert: Body 15 / Over Shield
				Body_Central_Perk_3_1 = 0, -- Max: 1 / Expert: Body 15 / Grit
				Body_Central_Perk_3_2 = 0, -- Max: 1 / Expert: Body 15 / Juggernaut
				Body_Central_Perk_3_4 = 0, -- Max: 1 / Expert: Body 15 / Unstoppable
				Body_Inbetween_Right_3 = 0, -- Max: 1 / Expert: Body 15 / Schadenfreude
				Body_Right_Milestone_3 = 0, -- Max: 3 / Expert: Body 15 / Ground Slam
				Body_Right_Perk_3_1 = 0, -- Max: 1 / Expert: Body 15 / Earthshaker
				Body_Right_Perk_3_2 = 0, -- Max: 1 / Expert: Body 15 / Divide and Conquer
				Body_Master_Perk_1 = 0, -- Max: 1 / Master: Body 20 / Rip and Tear
				Body_Master_Perk_2 = 0, -- Max: 1 / Master: Body 20 / Ceaseless Lead
				Body_Master_Perk_3 = 0, -- Max: 1 / Master: Body 20 / Sadism
				Body_Master_Perk_5 = 0, -- Max: 1 / Master: Body 20 / Savage Sling
			},
			Reflexes = {
				Reflexes_Left_Milestone_1 = 0, -- Max: 1 / Rookie: Reflexes 4 / Vehicle Stuntman
				Reflexes_Central_Milestone_1 = 0, -- Max: 1 / Rookie: Reflexes 4 / Evasion
				Reflexes_Central_Perk_1_1 = 0, -- Max: 1 / Rookie: Reflexes 4 / Slide longer
				Reflexes_Central_Perk_1_2 = 0, -- Max: 1 / Rookie: Reflexes 4 / Reload Mania
				Reflexes_Central_Perk_1_3 = 0, -- Max: 1 / Rookie: Reflexes 4 / NAN Increase dodge speed
				Reflexes_Central_Perk_1_4 = 0, -- Max: 1 / Rookie: Reflexes 4 / Dexterity
				Reflexes_Left_Milestone_2 = 0, -- Max: 2 / Adept: Reflexes 9 / RestedAndSteady
				Reflexes_Left_Perk_2_2 = 0, -- Max: 1 / Adept: Reflexes 9 / Reload Mania
				Reflexes_Left_Perk_2_3 = 0, -- Max: 1 / Adept: Reflexes 9 / Energy Conservation
				Reflexes_Left_Perk_2_4 = 0, -- Max: 1 / Adept: Reflexes 9 / Steady reload
				Reflexes_Central_Milestone_2 = 0, -- Max: 2 / Adept: Reflexes 9 / Dash
				Reflexes_Central_Perk_2_1 = 0, -- Max: 1 / Adept: Reflexes 9 / Mad Dash
				Reflexes_Central_Perk_2_2 = 0, -- Max: 1 / Adept: Reflexes 9 / Evasive Dash
				Reflexes_Central_Perk_2_3 = 0, -- Max: 1 / Adept: Reflexes 9 / Deadly Acrobatics
				Reflexes_Central_Perk_2_4 = 0, -- Max: 1 / Adept: Reflexes 9 / Steady Dash
				Reflexes_Inbetween_Right_2 = 0, -- Max: 1 / Adept: Reflexes 9 / Leap Attacks
				Reflexes_Right_Milestone_2 = 0, -- Max: 2 / Adept: Reflexes 9 / Bullet Deflect
				Reflexes_Right_Perk_2_1 = 0, -- Max: 1 / Adept: Reflexes 9 / Deflecting Bullets
				Reflexes_Right_Perk_2_2 = 0, -- Max: 1 / Adept: Reflexes 9 / Deadly Counter
				Reflexes_Right_Perk_2_3 = 0, -- Max: 1 / Adept: Reflexes 9 / Bullet Time
				Reflexes_Left_Milestone_3 = 0, -- Max: 3 / Expert: Reflexes 15 / Sharpshooter
				Reflexes_Left_Perk_3_1 = 0, -- Max: 1 / Expert: Reflexes 15 / Solid Footwork
				Reflexes_Left_Perk_3_2 = 0, -- Max: 1 / Expert: Reflexes 15 / Spray and Pray
				Reflexes_Left_Perk_3_3 = 0, -- Max: 1 / Expert: Reflexes 15 / Razor Sharp
				Reflexes_Left_Perk_3_4 = 0, -- Max: 1 / Expert: Reflexes 15 / NAN Hipshot Stamina
				Reflexes_Inbetween_Left_3 = 0, -- Max: 1 / Expert: Reflexes 15 / Air Kerenzikov
				Reflexes_Central_Milestone_3 = 0, -- Max: 3 / Expert: Reflexes 15 / AirDash
				Reflexes_Central_Perk_3_2 = 0, -- Max: 1 / Expert: Reflexes 15 / The Art of Falling
				Reflexes_Central_Perk_3_3 = 0, -- Max: 1 / Expert: Reflexes 15 / Like the Wind
				Reflexes_Right_Milestone_3 = 0, -- Max: 3 / Expert: Reflexes 15 / Finishers
				Reflexes_Right_Perk_3_1 = 0, -- Max: 1 / Expert: Reflexes 15 / Blade Dance
				Reflexes_Right_Perk_3_3 = 0, -- Max: 1 / Expert: Reflexes 15 / Opportunistic Finisher
				Reflexes_Right_Perk_3_4 = 0, -- Max: 1 / Expert: Reflexes 15 / Leap Finisher
				Reflexes_Master_Perk_1 = 0, -- Max: 1 / Master: Reflexes 20 / Precision
				Reflexes_Master_Perk_2 = 0, -- Max: 1 / Master: Reflexes 20 / Gunzerker
				Reflexes_Master_Perk_3 = 0, -- Max: 1 / Master: Reflexes 20 / FloorIsLava
				Reflexes_Master_Perk_5 = 0, -- Max: 1 / Master: Reflexes 20 / Way of the Blood
			},
			TechnicalAbility = {
				Tech_Left_Milestone_1 = 0, -- Max: 1 / Rookie: TechnicalAbility 4 / Killing enemies slightly regenerates the charges of the healing items and grenades.
				Tech_Left_Perk_1_1 = 0, -- Max: 1 / Rookie: TechnicalAbility 4 / Last charge of healing item is 30% more effective.
				Tech_Left_Perk_1_2 = 0, -- Max: 1 / Rookie: TechnicalAbility 4 / Regeneration rate of the first healing item charge is increased by 30%
				Tech_Right_Milestone_1 = 0, -- Max: 1 / Rookie: TechnicalAbility 4 / Gearhead
				Tech_Central_Milestone_2 = 0, -- Max: 2 / Adept: TechnicalAbility 9 / Cyberware Tinkerer
				Tech_Central_Perk_2_1 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Driver Update
				Tech_Central_Perk_2_2 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Decentralized
				Tech_Central_Perk_2_3 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Lucky Find
				Tech_Central_Perk_2_4 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Iron Man
				Tech_Inbetween_Right_2 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Connoisseur
				Tech_Left_Milestone_2 = 0, -- Max: 2 / Adept: TechnicalAbility 9 / +1 Max Healing item charge. Recharge speed of healing items is 75% faster outside of combat
				Tech_Left_Perk_2_1 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / +1 Max Grenades charge. Recharge speed of grenades is 250% faster outside of combat.
				Tech_Left_Perk_2_2 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / If you have no healing item charges, Killing an enemy while at critical health, instantly regenerates a healing item charge
				Tech_Left_Perk_2_3 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / Application of healing items is faster during the combat.
				Tech_Left_Perk_2_4 = 0, -- Max: 1 / Adept: TechnicalAbility 9 / While having no grenade charges, the regen rate of grenades is increased by 75%
				Tech_Central_Milestone_3 = 0, -- Max: 3 / Expert: TechnicalAbility 15 / Cyberware Expert
				Tech_Central_Perk_3_1 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Extended Warranty
				Tech_Central_Perk_3_2 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Ambidextrous
				Tech_Central_Perk_3_3 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Cyberware Master
				Tech_Central_Perk_3_4 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Chromed Out
				Tech_Inbetween_Left_3 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Doom Launcher
				Tech_Left_Milestone_3 = 0, -- Max: 3 / Expert: TechnicalAbility 15 / Each explosion you cause increases your movement speed by 5% and explosion damage by 10% for 8s (50% cap). Getting hit by that explosion gives 2 stacks.
				Tech_Left_Perk_3_01 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / 50% resistance to all explosions caused by your attacks (grenades, exploding barrels, shooting grenades)
				Tech_Left_Perk_3_2 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Reaching 5 stacks of Maniac recharges 1 Grenade charge. Player loses all Maniac stacks.
				Tech_Left_Perk_3_3 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Throwing Flash, Smoke or Recon grenades costs half of the charge
				Tech_Left_Perk_3_4 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / You also get damage mitigation chance equal to double the amount of Maniac speed bonus.
				Tech_Right_Milestone_3 = 0, -- Max: 3 / Expert: TechnicalAbility 15 / Releasing trigger at exact moment when shot is fully charged releases stronger shot and restores the energy cost
				Tech_Right_Perk_3_1 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / You can now hold tech weapons at full charge.
				Tech_Right_Perk_3_2 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Increases time window of perfect discharge
				Tech_Right_Perk_3_3 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Perfect discharges ignore enemy armor
				Tech_Right_Perk_3_4 = 0, -- Max: 1 / Expert: TechnicalAbility 15 / Perfect discharge increases charge speed by 10% for next shot. Max 5 stacks
				Tech_Master_Perk_2 = 0, -- Max: 1 / Master: TechnicalAbility 20 / Activating iconic CW starts the countdown x SEC. During the coutdown we get damage reduction x%. After the countdown we explode damage + stun electro. Damage scales with amount and rarity of CW we have installed
				Tech_Master_Perk_3 = 0, -- Max: 1 / Master: TechnicalAbility 20 / Edgerunner
				Tech_Master_Perk_5 = 0, -- Max: 1 / Master: TechnicalAbility 20 / Perfect discharge deal bonus Electric damage and release electric arc towards up to 2 nearby targets
			},
			Intelligence = {
				Intelligence_Left_Milestone_1 = 0, -- Max: 1 / Rookie: Intelligence 4 / Third Eye
				Intelligence_Left_Perk_1_1 = 0, -- Max: 1 / Rookie: Intelligence 4 / Environment I
				Intelligence_Left_Perk_1_2 = 0, -- Max: 1 / Rookie: Intelligence 4 / Access Points I
				Intelligence_Central_Milestone_1 = 0, -- Max: 1 / Rookie: Intelligence 4 / Quickhacking I
				Intelligence_Central_Perk_1_1 = 0, -- Max: 1 / Rookie: Intelligence 4 / Stealth Hacks I
				Intelligence_Central_Perk_1_2 = 0, -- Max: 1 / Rookie: Intelligence 4 / Look behind you
				Intelligence_Central_Perk_1_3 = 0, -- Max: 1 / Rookie: Intelligence 4 / Look behind you
				Intelligence_Right_Milestone_1 = 0, -- Max: 1 / Rookie: Intelligence 4 / Vehicle Protocols
				Intelligence_Left_Milestone_2 = 0, -- Max: 2 / Adept: Intelligence 9 / Hack Queue
				Intelligence_Left_Perk_2_1 = 0, -- Max: 1 / Adept: Intelligence 9 / Counter-Hack: When an enemy netrunner is hacking you, you can hack them back even through obstacles and all hacks on them cost {float_0} RAM less
				Intelligence_Left_Perk_2_2 = 0, -- Max: 1 / Adept: Intelligence 9 / Waste Not
				Intelligence_Left_Perk_2_3 = 0, -- Max: 1 / Adept: Intelligence 9 / Counter-Hack II: Hacking enemy netrunner when they are hacking you now applies your hacks on all enemies in their squad.
				Intelligence_Left_Perk_2_4 = 0, -- Max: 1 / Adept: Intelligence 9 / Networking III
				Intelligence_Central_Milestone_2 = 0, -- Max: 2 / Adept: Intelligence 9 / Level 1: +50% RAM recovery rate increase.\\nLevel 2: NPC being under control, covert or distract quickhacks, receives 150% damage from combat hacks.
				Intelligence_Central_Perk_2_1 = 0, -- Max: 1 / Adept: Intelligence 9 / Combo Hacks II
				Intelligence_Central_Perk_2_2 = 0, -- Max: 1 / Adept: Intelligence 9 / Combo Hacks I
				Intelligence_Central_Perk_2_3 = 0, -- Max: 1 / Adept: Intelligence 9 / Combo Hacks III
				Intelligence_Central_Perk_2_4 = 0, -- Max: 1 / Adept: Intelligence 9 / Stealth takedowns when your position is being revealed resets the revealing progress.
				Intelligence_Inbetween_Right_2 = 0, -- Max: 1 / Adept: Intelligence 9 / Smart RAM Recycle: Smart weapon kills recovers RAM equal to {int_0}% of all quickhacks affecting the target.
				Intelligence_Inbetween_Left_2 = 0, -- Max: 1 / Adept: Intelligence 9 / Monowire I - Monowire attacks recover {float_0} RAM per attack. The amount is increased to {float_1} if the enemy is hacked or has hack uploading
				Intelligence_Right_Milestone_2 = 0, -- Max: 2 / Adept: Intelligence 9 / Smart Targeting Expert
				Intelligence_Right_Perk_2_1 = 0, -- Max: 1 / Adept: Intelligence 9 / Smart Gun Continous Lock
				Intelligence_Right_Perk_2_2 = 0, -- Max: 1 / Adept: Intelligence 9 / Smart Gun Calculated Accuracy
				Intelligence_Left_Milestone_3 = 0, -- Max: 3 / Expert: Intelligence 15 / Milestone - Hack Queue Mastery
				Intelligence_Left_Perk_3_1 = 0, -- Max: 1 / Expert: Intelligence 15 / Queue III
				Intelligence_Left_Perk_3_2 = 0, -- Max: 1 / Expert: Intelligence 15 / First hack in a hack queue now also uploads x% faster
				Intelligence_Left_Perk_3_4 = 0, -- Max: 1 / Expert: Intelligence 15 / Monowire II - Finisher is available on low health enemies. The health threshold is increased with each hack in enemy's queue. Finishers recover {int_0} health and {int_1} RAM;
				Intelligence_Inbetween_Left_3 = 0, -- Max: 1 / Expert: Intelligence 15 / Queue Overclock
				Intelligence_Central_Milestone_3 = 0, -- Max: 3 / Expert: Intelligence 15 / Overclock I
				Intelligence_Central_Perk_3_1 = 0, -- Max: 1 / Expert: Intelligence 15 / Blood Magic - During overclock quickhacks deal more damage the less health you have. Up to +{int_0}%
				Intelligence_Central_Perk_3_2 = 0, -- Max: 1 / Expert: Intelligence 15 / Overclock IV - In overclock state, all your RAM recovery and regeneration is also applied to your health instead.
				Intelligence_Central_Perk_3_3 = 0, -- Max: 1 / Expert: Intelligence 15 / Overclock V - Activating Overlock heals you for {float_0} x your Max Ram
				Intelligence_Right_Milestone_3 = 0, -- Max: 3 / Expert: Intelligence 15 / Extra Acquisition
				Intelligence_Right_Perk_3_1 = 0, -- Max: 1 / Expert: Intelligence 15 / Fasttrack
				Intelligence_Right_Perk_3_2 = 0, -- Max: 1 / Expert: Intelligence 15 / Terminal Velocity
				Intelligence_Master_Perk_1 = 0, -- Max: 1 / Master: Intelligence 20 / Queue IV
				Intelligence_Master_Perk_3 = 0, -- Max: 1 / Master: Intelligence 20 / Overclock III
				Intelligence_Master_Perk_4 = 0, -- Max: 1 / Master: Intelligence 20 / SMART Overclock
			},
			Cool = {
				Cool_Left_Milestone_1 = 0, -- Max: 1 / Rookie: Cool 4 / Road Warrior
				Cool_Central_Milestone_1 = 0, -- Max: 1 / Rookie: Cool 4 / Cat Moves
				Cool_Central_Perk_1_1 = 0, -- Max: 1 / Rookie: Cool 4 / Take Cover
				Cool_Central_Perk_1_2 = 0, -- Max: 1 / Rookie: Cool 4 / Dodging while crouching
				Cool_Central_Perk_1_4 = 0, -- Max: 1 / Rookie: Cool 4 / Snap To cover
				Cool_Right_Milestone_1 = 0, -- Max: 1 / Rookie: Cool 4 / Silent Attacks
				Cool_Right_Perk_1_1 = 0, -- Max: 1 / Rookie: Cool 4 / Gag: Hitting enemies after being discovered can delay alarming whole encounter
				Cool_Right_Perk_1_2 = 0, -- Max: 1 / Rookie: Cool 4 / Kills in stealth increase movement speed
				Cool_Left_Milestone_2 = 0, -- Max: 2 / Adept: Cool 9 / Focus
				Cool_Left_Perk_2_1 = 0, -- Max: 1 / Adept: Cool 9 / Vision Boost
				Cool_Left_Perk_2_2 = 0, -- Max: 1 / Adept: Cool 9 / Relaxed
				Cool_Left_Perk_2_3 = 0, -- Max: 1 / Adept: Cool 9 / Too cool for that
				Cool_Left_Perk_2_4 = 0, -- Max: 1 / Adept: Cool 9 / Calculated Shots
				Cool_Inbetween_Left_2 = 0, -- Max: 1 / Adept: Cool 9 / Long Range Bonus
				Cool_Central_Milestone_2 = 0, -- Max: 2 / Adept: Cool 9 / Double Trouble
				Cool_Central_Perk_2_1 = 0, -- Max: 1 / Adept: Cool 9 / Two Right Hands
				Cool_Central_Perk_2_2 = 0, -- Max: 1 / Adept: Cool 9 / Triple Tequila
				Cool_Central_Perk_2_3 = 0, -- Max: 1 / Adept: Cool 9 / Splash of Love
				Cool_Central_Perk_2_4 = 0, -- Max: 1 / Adept: Cool 9 / HighTab
				Cool_Right_Milestone_2 = 0, -- Max: 2 / Adept: Cool 9 / PoisonThrows
				Cool_Right_Perk_2_1 = 0, -- Max: 1 / Adept: Cool 9 / CorrosivePoison
				Cool_Right_Perk_2_2 = 0, -- Max: 1 / Adept: Cool 9 / Blinding Headshots
				Cool_Right_Perk_2_3 = 0, -- Max: 1 / Adept: Cool 9 / Deflecting Bullets
				Cool_Right_Perk_2_4 = 0, -- Max: 1 / Adept: Cool 9 / Reverse Poison
				Cool_Left_Milestone_3 = 0, -- Max: 3 / Expert: Cool 15 / Deadeye
				Cool_Left_Perk_3_1 = 0, -- Max: 1 / Expert: Cool 15 / Slow down grenades
				Cool_Left_Perk_3_2 = 0, -- Max: 1 / Expert: Cool 15 / Hold breath slows time
				Cool_Left_Perk_3_3 = 0, -- Max: 1 / Expert: Cool 15 / GrenadeTrickshot
				Cool_Left_Perk_3_4 = 0, -- Max: 1 / Expert: Cool 15 / GrenadeTrickshot
				Cool_Central_Milestone_3 = 0, -- Max: 3 / Expert: Cool 15 / Ninja Moves
				Cool_Central_Perk_3_1 = 0, -- Max: 1 / Expert: Cool 15 / Like the wind
				Cool_Central_Perk_3_2 = 0, -- Max: 1 / Expert: Cool 15 / Like the wind
				Cool_Central_Perk_3_4 = 0, -- Max: 1 / Expert: Cool 15 / Like the wind
				Cool_Inbetween_Left_3 = 0, -- Max: 1 / Expert: Cool 15 / Long Range Bonus
				Cool_Inbetween_Right_3 = 0, -- Max: 1 / Expert: Cool 15 / You can now launch for finisher from longer distance on each enemy hit with a thrown weapon.
				Cool_Right_Milestone_3 = 0, -- Max: 3 / Expert: Cool 15 / Juggler - Return throwables on critical/headshot kills
				Cool_Right_Perk_3_1 = 0, -- Max: 1 / Expert: Cool 15 / Come Back to Papa
				Cool_Right_Perk_3_2 = 0, -- Max: 1 / Expert: Cool 15 / Melee Finisher
				Cool_Right_Perk_3_4 = 0, -- Max: 1 / Expert: Cool 15 / Sleight of hand
				Cool_Master_Perk_1 = 0, -- Max: 1 / Master: Cool 20 / Composure - bonus to headshots at full stamina
				Cool_Master_Perk_2 = 0, -- Max: 1 / Master: Cool 20 / PistolsMasterPerk
				Cool_Master_Perk_4 = 0, -- Max: 1 / Master: Cool 20 / Auto crits when throwing during dash, dodge, slide
			},
			Relic = {
				Espionage_Central_Milestone_1 = 0, -- Max: 1 / Cost: 3 Relic point(s) / New arms CW ability unlocked
				Espionage_Central_Perk_1_1 = 0, -- Max: 1 / Cost: 1 Relic point(s) / Adds one more charge to the Projectile Launcher.
				Espionage_Central_Perk_1_2 = 0, -- Max: 1 / Cost: 1 Relic point(s) / The new charged attack from Gorilla Arms now knocks down enemies on the inpact.
				Espionage_Central_Perk_1_3 = 0, -- Max: 1 / Cost: 1 Relic point(s) / Monowire ability power-up
				Espionage_Central_Perk_1_4 = 0, -- Max: 1 / Cost: 1 Relic point(s) / All leaping attacks now cripple enemies and apply a debuff on them that raises the dismemberment chance against them for the next {float_0} seconds.
				Espionage_Left_Milestone_Perk = 0, -- Max: 1 / Cost: 3 Relic point(s) / Exit combat on activating Optical Camo
				Espionage_Left_Perk_1_2 = 0, -- Max: 1 / Cost: 1 Relic point(s) / Avoid Combat on dodge
				Espionage_Right_Milestone_1 = 0, -- Max: 1 / Cost: 3 Relic point(s) / While in combat you can now analyze enemy's internal tech vulnerabilities - Cyberware Breaches. Hits to the Breaches always deal crit damage and penetrate armour. Upon receiving enough damage Breaches blow up, creating an EMP explosion that deals damage to everyone in a radius of 3m.
				Espionage_Right_Perk_1_1 = 0, -- Max: 1 / Cost: 1 Relic point(s) / Destroying breaches now grants a stacking bonus making them appear {int_0}% more often and increasing all critical damage by {int_1}. Reaching the maximum number of stacks {int_2} doubles the effects. Lasts {float_3}
			},
		},
	},
}
