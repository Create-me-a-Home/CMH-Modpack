# CreateMeAHome CPU override: branch Ethereal Lance timings by type once per tick.
scoreboard players add @s stellarity.eol.attack_duration 1

execute facing entity @p eyes run tp @s ^ ^ ^0.023

# Type branches
execute if score #ethereal_lance.type stellarity.misc matches 1 run function cmh_cpu:stellarity/eol/ethereal_lance_type_1
execute if score #ethereal_lance.type stellarity.misc matches 2 run function cmh_cpu:stellarity/eol/ethereal_lance_type_2
execute if score #ethereal_lance.type stellarity.misc matches 3 run function cmh_cpu:stellarity/eol/ethereal_lance_type_3



execute if score @s stellarity.eol.attack_duration matches 55.. run tag @s remove stellarity.eol.face_player
execute if score @s stellarity.eol.attack_duration matches 55.. run tag @s remove stellarity.eol.ethereal_lance
