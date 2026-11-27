const { get, set } = require('./storage');
const { t } = require('./i18n');

const GROUPS = {
  sauce: ['sauceClassic', 'sauceSesame', 'sauceGarlic', 'sauceDuo', 'sauceDry'],
  spice: ['spiceNone', 'spiceMild', 'spiceMedium', 'spiceExtra'],
  options: ['extraSauce', 'lightSauce', 'sauceOnSide', 'crispy']
};
const KEY = 'kuri_last_flavor';

function normalize(snapshot = {}) {
  const source = snapshot || {};
  const valid = (group, value) => GROUPS[group].some(key => t(key, 'zh') === value);
  return {
    sauce: valid('sauce', source.sauce) ? source.sauce : t('sauceClassic', 'zh'),
    spice: valid('spice', source.spice) ? source.spice : t('spiceMedium', 'zh'),
    options: Array.isArray(source.options)
      ? [...new Set(source.options.filter(value => valid('options', value)))]
      : [],
    note: typeof source.note === 'string' ? source.note.slice(0, 240) : ''
  };
}

function getFlavor() {
  return normalize(get(KEY));
}

function saveFlavor(flavor) {
  set(KEY, normalize(flavor));
}

function flavorChoices(flavor, lang) {
  return Object.fromEntries(Object.entries(GROUPS).map(([group, keys]) => [
    group,
    keys.map(key => {
      const value = t(key, 'zh');
      return {
        value,
        text: t(key, lang),
        selected: group === 'options' ? flavor.options.includes(value) : flavor[group] === value
      };
    })
  ]));
}

function flavorText(snapshot, lang) {
  if (!snapshot) return '';
  const translate = (group, value) => {
    const key = GROUPS[group].find(key => t(key, 'zh') === value);
    return key ? t(key, lang) : value;
  };
  return [
    translate('sauce', snapshot.sauce),
    translate('spice', snapshot.spice),
    ...(Array.isArray(snapshot.options) ? snapshot.options.map(value => translate('options', value)) : []),
    snapshot.note
  ].filter(Boolean).join(' · ');
}

module.exports = { getFlavor, saveFlavor, flavorChoices, flavorText };
