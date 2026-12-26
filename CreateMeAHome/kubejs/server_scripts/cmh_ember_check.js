// Ember's mods are under Ember's Modding License: the server pack cannot ship them and gets
// DOWNLOAD-EMBER-MODS.txt instead. This warns a server run without them, in the log at load and
// after "Done", and in chat to operators. It only asks the loader which mods are present.
var CMH_EMBER_MODS = [
  ['embersatlas', "Ember's Atlas", 'https://modrinth.com/mod/embers-atlas'],
  ['embersquesting', "Ember's Questing", 'https://modrinth.com/mod/embers-questing'],
  ['embersteamsandclaims', "Ember's Teams and Claims", 'https://modrinth.com/mod/embers-teams-and-claims'],
  ['embersrestrictionslib', "Ember's Restrictions Lib", 'https://modrinth.com/mod/embers-restrictions-lib']
]
var CMH_EMBER_MISSING = CMH_EMBER_MODS.filter(mod => !Platform.isLoaded(mod[0]))

function cmhEmberWarn() {
  if (CMH_EMBER_MISSING.length == 0) return
  console.warn(`Ember's mods are missing on this server: ${CMH_EMBER_MISSING.map(mod => mod[1]).join(', ')}.`)
  console.warn('To install them, run the commands of DOWNLOAD-EMBER-MODS.txt in the server folder, then restart. Pages: '
    + CMH_EMBER_MISSING.map(mod => mod[2]).join(' '))
  console.warn("A world that already ran with Ember's mods can lose data if it restarts without them, at least its Atlas items: back up the world first.")
}

cmhEmberWarn()
ServerEvents.loaded(event => cmhEmberWarn())

PlayerEvents.loggedIn(event => {
  var player = event.player
  if (CMH_EMBER_MISSING.length == 0 || !player || player.fake || !player.op) return
  player.tell(Text.translate('cmh.ember_check.missing').gold())
  CMH_EMBER_MISSING.forEach(mod => player.tell(Text.of(` - ${mod[1]}`).yellow().underlined().clickOpenUrl(mod[2])))
  player.tell(Text.translate('cmh.ember_check.install'))
  player.tell(Text.translate('cmh.ember_check.risk').red())
})
