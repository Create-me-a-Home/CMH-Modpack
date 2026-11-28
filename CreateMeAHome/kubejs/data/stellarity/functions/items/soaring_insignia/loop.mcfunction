# CreateMeAHome CPU override: check cheap tags/scores before Stellarity predicates.
effect clear @s levitation
effect clear @s slow_falling

execute if entity @s[predicate=stellarity:utils/player/is_sneaking] at @s unless block ~ ~ ~ #stellarity:liquids run function stellarity:items/soaring_insignia/checks_sneaking
execute if entity @s[tag=stellarity.insignia.flying,predicate=!stellarity:utils/player/is_sneaking] run effect give @s levitation infinite 255 true

execute if data entity @s[tag=stellarity.insignia.flying] {OnGround:1b} run function stellarity:items/soaring_insignia/stop_flight
execute at @s if block ~ ~ ~ #stellarity:liquids run function stellarity:items/soaring_insignia/stop_flight
