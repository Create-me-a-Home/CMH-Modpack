// Enchanted book icons of CMH Enchanted Book Piles (one per enchantment and level, drawn for the pack: see CREDITS.md),
// shown without CIT Resewn: a client-only model property read by kubejs/assets/minecraft/models/item/enchanted_book.json.
// Values sit between two override thresholds (n/1000); 0 keeps the vanilla book (enchantment without an icon).
// A level above the book's maximum shows the top level. Several enchantments: the book shows its highest one, at its level;
// on a tie the first enchantment of the book wins, as on its pile and in the bookshelf.
const CMH_BOOK_VALUES = {
  'alexscaves:arrow_inducting': [0.0015],
  'alexscaves:astral_transferring': [0.0025],
  'alexscaves:bonking': [0.0035],
  'alexscaves:bouncing_bolt': [0.0045],
  'alexscaves:bouncy_ball': [0.0055, 0.0065, 0.0075],
  'alexscaves:charting_call': [0.0085, 0.0095, 0.0105, 0.0115],
  'alexscaves:chomping_spirit': [0.0125, 0.0135],
  'alexscaves:crystallization': [0.0145],
  'alexscaves:dark_nock': [0.0155, 0.0165, 0.0175],
  'alexscaves:dazing_sweep': [0.0185, 0.0195],
  'alexscaves:detonating_death': [0.0205],
  'alexscaves:double_stab': [0.0215],
  'alexscaves:energy_efficiency': [0.0225, 0.0235, 0.0245],
  'alexscaves:enveloping_bubble': [0.0255],
  'alexscaves:explosive_flavor': [0.0265],
  'alexscaves:far_flung': [0.0275, 0.0285, 0.0295],
  'alexscaves:ferrous_haste': [0.0305],
  'alexscaves:field_extension': [0.0315, 0.0325, 0.0335, 0.0345],
  'alexscaves:flinging': [0.0355, 0.0365, 0.0375],
  'alexscaves:gamma_ray': [0.0385],
  'alexscaves:heavy_slam': [0.0395, 0.0405, 0.0415],
  'alexscaves:herd_phalanx': [0.0425, 0.0435, 0.0445],
  'alexscaves:humungous_hex': [0.0455, 0.0465],
  'alexscaves:impending_stab': [0.0475, 0.0485, 0.0495],
  'alexscaves:lasting_morale': [0.0505, 0.0515, 0.0525],
  'alexscaves:multiple_mint': [0.0535, 0.0545],
  'alexscaves:peppermint_punting': [0.0555],
  'alexscaves:plummeting_flight': [0.0565, 0.0575, 0.0585],
  'alexscaves:precise_volley': [0.0595],
  'alexscaves:rapid_possession': [0.0605, 0.0615, 0.0625],
  'alexscaves:relentless_darkness': [0.0635],
  'alexscaves:sated_blade': [0.0645, 0.0655],
  'alexscaves:sea_swing': [0.0665],
  'alexscaves:seapairing': [0.0675],
  'alexscaves:second_wave': [0.0685],
  'alexscaves:seekcandy': [0.0695],
  'alexscaves:shaded_respite': [0.0705],
  'alexscaves:sharp_cane': [0.0715, 0.0725],
  'alexscaves:sightless': [0.0735],
  'alexscaves:soak_seeking': [0.0745, 0.0755, 0.0765],
  'alexscaves:solar': [0.0775],
  'alexscaves:spell_lasting': [0.0785, 0.0795, 0.0805],
  'alexscaves:straight_hook': [0.0815],
  'alexscaves:swiftwood': [0.0825, 0.0835, 0.0845],
  'alexscaves:targeted_ricochet': [0.0855],
  'alexscaves:taxing_bellow': [0.0865],
  'alexscaves:triple_splash': [0.0875],
  'alexscaves:triple_split': [0.0885],
  'alexscaves:tsunami': [0.0895],
  'alexscaves:twilight_perfection': [0.0905, 0.0915, 0.0925],
  'alexscaves:x_ray': [0.0935],
  'betterarcheology:penetrating_strike': [0.0945],
  'betterarcheology:soaring_winds': [0.0955],
  'betterarcheology:tunneling': [0.0965],
  'clutter:greed': [0.0975, 0.0985, 0.0995],
  'clutter:necrosis': [0.1005, 0.1015, 0.1025, 0.1035],
  'create:capacity': [0.1045, 0.1055, 0.1065],
  'create:potato_recovery': [0.1075, 0.1085, 0.1095],
  'deeperdarker:catalysis': [0.1105, 0.1115, 0.1125],
  'deeperdarker:sculk_smite': [0.1135, 0.1145, 0.1155, 0.1165, 0.1175],
  'farmersdelight:backstabbing': [0.1185, 0.1195, 0.1205],
  'minecraft:aqua_affinity': [0.1215],
  'minecraft:bane_of_arthropods': [0.1225, 0.1235, 0.1245, 0.1255, 0.1265],
  'minecraft:binding_curse': [0.1275],
  'minecraft:blast_protection': [0.1285, 0.1295, 0.1305, 0.1315],
  'minecraft:channeling': [0.1325],
  'minecraft:depth_strider': [0.1335, 0.1345, 0.1355],
  'minecraft:efficiency': [0.1365, 0.1375, 0.1385, 0.1395, 0.1405],
  'minecraft:feather_falling': [0.1415, 0.1425, 0.1435, 0.1445],
  'minecraft:fire_aspect': [0.1455, 0.1465],
  'minecraft:fire_protection': [0.1475, 0.1485, 0.1495, 0.1505],
  'minecraft:flame': [0.1515],
  'minecraft:fortune': [0.1525, 0.1535, 0.1545],
  'minecraft:frost_walker': [0.1555, 0.1565],
  'minecraft:impaling': [0.1575, 0.1585, 0.1595, 0.1605, 0.1615],
  'minecraft:infinity': [0.1625],
  'minecraft:knockback': [0.1635, 0.1645],
  'minecraft:looting': [0.1655, 0.1665, 0.1675],
  'minecraft:loyalty': [0.1685, 0.1695, 0.1705],
  'minecraft:luck_of_the_sea': [0.1715, 0.1725, 0.1735],
  'minecraft:lunge': [0.1745, 0.1755, 0.1765],
  'minecraft:lure': [0.1775, 0.1785, 0.1795],
  'minecraft:mending': [0.1805],
  'minecraft:multishot': [0.1815],
  'minecraft:piercing': [0.1825, 0.1835, 0.1845, 0.1855],
  'minecraft:power': [0.1865, 0.1875, 0.1885, 0.1895, 0.1905],
  'minecraft:projectile_protection': [0.1915, 0.1925, 0.1935, 0.1945],
  'minecraft:protection': [0.1955, 0.1965, 0.1975, 0.1985],
  'minecraft:punch': [0.1995, 0.2005],
  'minecraft:quick_charge': [0.2015, 0.2025, 0.2035],
  'minecraft:respiration': [0.2045, 0.2055, 0.2065],
  'minecraft:riptide': [0.2075, 0.2085, 0.2095],
  'minecraft:sharpness': [0.2105, 0.2115, 0.2125, 0.2135, 0.2145],
  'minecraft:silk_touch': [0.2155],
  'minecraft:smite': [0.2165, 0.2175, 0.2185, 0.2195, 0.2205],
  'minecraft:soul_speed': [0.2215, 0.2225, 0.2235],
  'minecraft:sweeping': [0.2245, 0.2255, 0.2265],
  'minecraft:swift_sneak': [0.2275, 0.2285, 0.2295],
  'minecraft:thorns': [0.2305, 0.2315, 0.2325],
  'minecraft:unbreaking': [0.2335, 0.2345, 0.2355],
  'minecraft:vanishing_curse': [0.2365],
  'supplementaries:stasis': [0.2375],
  'things:retribution': [0.2385]
}

ItemEvents.modelProperties(event => {
  event.register('minecraft:enchanted_book', 'cmh:enchanted_book', stack => {
    // StoredEnchantments in the book's own order (stack.enchantments is a map, not in that order), so on a tie the first wins,
    // as on the pile and the shelf. shortcut: an id no longer registered (mod removed) still counts here, the pile skips it; check the registry if that matters.
    let nbt = stack.nbt
    if (!nbt) return 0
    let list = nbt.getList('StoredEnchantments', 10)
    let best = null, lv = 0
    for (let i = 0; i < list.size(); i++) {
      let e = list.getCompound(i), l = Number(e.getInt('lvl'))
      if (best === null || l > lv) { best = String(e.getString('id')); lv = l }
    }
    if (best === null) return 0
    if (best.indexOf(':') < 0) best = 'minecraft:' + best
    let vals = CMH_BOOK_VALUES[best]
    if (!vals) return 0
    if (!(lv >= 1)) lv = 1
    return vals[Math.min(lv, vals.length) - 1]
  })
})
