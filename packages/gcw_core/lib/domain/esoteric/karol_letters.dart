/// Wege des Roboters, um Buchstaben zu legen; aus der alten App.
///
/// `s` ist ein Schritt (mit Zahl mehrere), `m` eine Marke, `l` und `r` drehen
/// nach links und rechts. Jeder Weg beginnt oben links mit Blick nach unten und
/// endet ebenso rechts neben dem Buchstaben.
library;

const karolLetters = {
  ' ': 'ls7r',
  'A': 's3msmsmsmsmrrs3rsmlssmrslsmrsrsmssmrsmls3ls2lmsmsmsmsms3rs3r',
  'B': 'smsmsmsmsmsmsmlsmsmsmslsmsmslsmsmsmrsrs3lmsmslsmsmsmrsrs6r',
  'C': 's2ls4mlslsmsmsmslsmsmsmsmsmslsmsmsmslsms6rs3r',
  'D': 'smsmsmsmsmsmsmlsmsmsmslsmsmsmsmsmslsmsmsmrsrs6r',
  'E': 'smsmsmsmsmsmsmlsmsmsmsmls3ls2msmrs3rmsmsmsms3lsll',
  'F': 'smsmsmsmsmsmsmlsls3rmsmls3lsllmsmsmsmlsrs3r',
  'G': 's2msmsmsmsmslsmsmsmsmlsmsmsmlsmsmsrs3rmsmsmsrsmls3ls2ll',
  'H': 'smsmsmsmsmsmsmrrs3rsmsmsmsrmsmsmsmrrs4msmsmsrs3r',
  'I': 'slmsrmsmsmsmsmsmsmrsmrrs2mls6msrs3r',
  'J': 'smlsmsmsmsmrsmsmsmsmsmsrsmsmsmsrsmsms5rs7r',
  'K': 'smsmsmsmsmsmsmls4mlslsmsrsmslsmrsrsmslsmsrsms3lsll',
  'L': 'smsmsmsmsmsmsmlsmsmsmsms3ls7ll',
  'M': 'smsmsmsmsmsmsmlsls5mrsrsmlslsmsrsmrsmsmsmsmsmsmls3ls7ll',
  'N': 'smsmsmsmsmsmsmrrs6rsrsmlsrsmsmsmlsrsmslslmsmsmsmsmsmsmsrs3r',
  'O': 's2msmsmsmsmslsmsmsmslsmsmsmsmsmslsmsmsmsrsrs7r',
  'P': 'smsmsmsmsmsmsmlsls3rmsmsmslsmsmslsmsmsmrsrs6r',
  'Q': 's2msmsmsmsmslsmsmsmsmlsmlsmsrsmrs2mlsmsmsmslsmsmsmrsrs6r',
  'R': 'smsmsmsmsmsmsmls4mlslsmsrsmslsmrrsmsmslsmsmslsmsmsmrsrs6r',
  'S': 's2ls4mlslsmsmsmslsmsmslsmsmsmsrsmsmsrsmsmsmsrsms6rs7r',
  'T': 'smlsmsmsmsmrsrs2lmsmsmsmsmsmls5ls7rr',
  'U': 'smsmsmsmsmsmslsmsmsmslsmsmsmsmsmsmmsrs3r',
  'V': 'smsmsmsmsmslsmsrsmlslsmrslsmsmsmsmsmsrs3r',
  'W': 'smsmsmsmsmsmslsmsmsmslsmsmsmsmsmsmls2ls4msmls5ls6rr',
  'X': 'smsms4msmlsls2ms2mrsrsmslsmls2ms2rsmrsms4msmls3ls7rr',
  'Y': 'smsmslsmrsmlsrsmsmsmlsls3msmrslsmsmsrs3r',
  'Z': 'slmsmsmsmsmrsmsrsmslsmsrsmslsmsmlsmsmsmsms3ls7rr',
  '0': 's2msmsmsmsmslsmsmsmslsmsmsmsmsmslsmsmsmls4mlslsmrslsms3rs4r',
  '1': 'sssmlslsmrslsmrrsmsmsmsmsmsmrrs7rs3r',
  '2': 'sssmllsmrslsmrsmsmrslsmrsmrslsmrslsmrslsmrslsmlsmsmsmsmls7rs3r',
  '3': 'ssmlslsmrsmsmsrsmsmsrsmsmrrs2rsmsmsrsmsmsmsrsms6rs7r',
  '4': 'lsrsmsmrslsmsmlsmsmsmsmls3lslsmsms2msmsmls4ls7rr',
  '5': 'ls4rsmrsmsmsmsmlsmsmsmlsmsmsmsrsmsmsrsmsmsmsrsms6rs7r',
  '6': 'ls4rs2mrsrsmlsmsmslsmsmsmlsmsmsmsrsmsmsrsmsmsmsrsmsms5rs7r',
  '7': 'smlsmsmsmsmrsmsmrslsmsmrslsmsmls5ls7rr',
  '8': 's3llmsmsrsmsmsmsrsmsmsrsmsmsmslsmsmslsmsmsmslsmsms5rs3r',
  '9': 's3mllsmsrsmsmsmsrsmsmsmsmsmsrsmsmsmsrsms2rsmsmsmls4rs4r',
  '°': 'smsmsmlsmsmlsmsmlsmrsrs4r',
  '.': 's7mls3ls7rr',
  ',': 's7mlslsms6rs3r',
};
