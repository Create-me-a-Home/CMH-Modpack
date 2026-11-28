// priority: 100

ServerEvents.recipes(event => {
  [
    'create:crushing/compat/biomeswevegone/brimstone_nether_gold_ore',
    'create:crushing/compat/biomeswevegone/blue_nether_gold_ore',
    'create:crushing/compat/biomeswevegone/blue_nether_quartz_ore',
    'create:crushing/compat/biomeswevegone/brimstone_nether_quartz_ore',
    'create:crushing/compat/biomeswevegone/cryptic_redstone_ore',
    'create:milling/compat/biomeswevegone/purple_rose',
    'create:milling/compat/biomeswevegone/orchid',
    'create:milling/compat/biomeswevegone/compat/biomeswevegone/winter_cyclamen',
    'create:milling/compat/biomeswevegone/compat/biomeswevegone/white_sage',
    'create:milling/compat/biomeswevegone/torch_ginger',
    'create:milling/compat/biomeswevegone/lolipop_flower',
    'create:pressing/compat/biomeswevegone/lush_grass_path',
    'create:mixing/amethyst_milk',
    'create:compacting/cheese_block',
    'create:emptying/jungle_red_grapejuice_bottle',
    'create:emptying/red_grapejuice_wine_bottle',
    'create:emptying/savanna_red_grapejuice_bottle',
    'create:mixing/milk_coffee',
    'create:emptying/white_grapejuice_wine_bottle',
    'create:emptying/savanna_white_grapejuice_bottle',
    'create:emptying/taiga_white_grapejuice_bottle',
    'create:emptying/taiga_red_grapejuice_bottle',
    'create:emptying/jungle_white_grapejuice_bottle'
  ].forEach(id => event.remove({ id: id }))
})
