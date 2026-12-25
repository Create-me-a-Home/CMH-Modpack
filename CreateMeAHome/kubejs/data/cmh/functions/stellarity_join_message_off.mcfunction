# Stellarity announces itself in chat (credits and links) on every world load. Turn off its own
# "Join Message" option and cancel the announcement it may already have scheduled for this load.
# The objective is created here too, so this works whether it runs before or after stellarity:init.
scoreboard objectives add stellarity.config.join_message dummy
scoreboard players set #stellarity.config stellarity.config.join_message 0
schedule clear stellarity:tellraw
