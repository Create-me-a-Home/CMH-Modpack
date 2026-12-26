// Ember's mods are under Ember's Modding License: the server pack cannot ship them and gets
// DOWNLOAD-EMBER-MODS.txt instead. This warns a server run without them, in the log at load and
// after "Done". No chat message: a client with Ember's mods is disconnected before it shows any.
// It only asks the loader which mods are present.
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
  console.warn("Until then, players are disconnected shortly after joining, and that join drops the Ember's Questing data saved in their player file: back up the world first.")
}

cmhEmberWarn()
ServerEvents.loaded(event => cmhEmberWarn())
