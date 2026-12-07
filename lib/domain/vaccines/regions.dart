/// Regioni e province autonome italiane, per scegliere il calendario
/// vaccinale. Il codice è quello salvato nel profilo del bambino.
class Region {
  const Region(this.code, this.name);
  final String code;
  final String name;
}

const regions = <Region>[
  Region('abruzzo', 'Abruzzo'),
  Region('basilicata', 'Basilicata'),
  Region('calabria', 'Calabria'),
  Region('campania', 'Campania'),
  Region('emilia-romagna', 'Emilia-Romagna'),
  Region('friuli-venezia-giulia', 'Friuli-Venezia Giulia'),
  Region('lazio', 'Lazio'),
  Region('liguria', 'Liguria'),
  Region('lombardia', 'Lombardia'),
  Region('marche', 'Marche'),
  Region('molise', 'Molise'),
  Region('bolzano', 'Provincia autonoma di Bolzano'),
  Region('trento', 'Provincia autonoma di Trento'),
  Region('piemonte', 'Piemonte'),
  Region('puglia', 'Puglia'),
  Region('sardegna', 'Sardegna'),
  Region('sicilia', 'Sicilia'),
  Region('toscana', 'Toscana'),
  Region('umbria', 'Umbria'),
  Region('valle-d-aosta', "Valle d'Aosta"),
  Region('veneto', 'Veneto'),
];

Region? regionByCode(String? code) {
  for (final r in regions) {
    if (r.code == code) return r;
  }
  return null;
}
