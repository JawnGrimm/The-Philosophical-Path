# Thinker Roster & Travel Map

This document defines each Thinker's primary home address and the intentional travel exceptions that may be represented by `ScheduledNPCSpot`. A Thinker's home is their canonical residence; a travel stop is a scheduled visit, not a second home.

The Hub, The World, and the Seven Domains are distinct map types. Travel between them must use the established world-routing and domain-travel systems.

## 1. Homebodies

These Thinkers ordinarily remain at their primary home address. Their lack of travel is intentional characterization, not missing schedule data.

| Thinker | Primary home | Travel behavior |
|---|---|---|
| Parmenides | Metaphysics — Unmoved Cube | Stays put; refuses to acknowledge motion. |
| Immanuel Kant | Ethics — Duty Hall | Stays put; clockwork routine and reliable office hours. |
| Baruch Spinoza | Epistemology — Geometric Study | Stays put; works on lenses and theorems. |
| Epicurus | Ethics — Walled Garden | Stays put; prefers bread, cheese, and friends. |
| Pyrrho | Epistemology — Mist Tower | Stays put; cannot decide whether going elsewhere is worthwhile. |
| Thomas Hobbes | Political Philosophy — Leviathan Courthouse | Stays put; paperwork and safety concerns keep him there. |
| Alan Turing | Philosophy of Mind — Imitation Parlor | Homebody. |
| William of Ockham | Logic — Razor Works | Homebody. |
| Oscar Wilde | Aesthetics — Velvet Salon | Homebody. |
| Walter Benjamin | Aesthetics — Copy Shop | Homebody. |

## 2. Core Travelers

These Thinkers make recurring visits among the Hub, The World, and early-access Domains.

| Thinker | Primary home | Scheduled travel stops | Character / reason |
|---|---|---|---|
| **Socrates** | Epistemology — Agora Steps | The Sevenfold — Fountain; The World — Wayside Inn; Ethics — Neighborhood Square | Questions newcomers' certainty and compares notes on their Travel Journals. |
| **David Hume** | Epistemology — Crooked Pint | The World — Wayside Inn; The Sevenfold — Café Patio; Philosophy of Mind — Mirror Lake | Pub-hops, dodges yesterday's bar tab, and checks whether anyone has found a “self.” |
| **Simone de Beauvoir** | Ethics — Neighborhood Bookshop | The World — Wayside Inn; Metaphysics — DIY Existence Shop; Political Philosophy — Pamphlet Press | Restless observer of people; visits Sartre, Wollstonecraft, and the Inn. |
| **Albert Camus** | Metaphysics — Overlook Café | The World — Quarry Hill; The World — Wayside Inn; Aesthetics — Misery Café | Smokes near Sisyphus's boulder and visits cafés. |
| **Diogenes** | Political Philosophy — Clay Barrel | The Sevenfold — Plaza; Ethics — outside Duty Hall; The World — Wayside Inn awning | Appears wherever people take rules, tollgates, or property too seriously. |
| **Aristotle** | Ethics — Neighborhood Square | The World — Wayside Inn; Metaphysics — Blueprint Plaza; Logic — Logic Tower | Escapes Ethics drama for a quiet drink or to argue softly with Plato. |
| **Mencius** | Ethics — Village Well | The World — Millbrook Orchard / Creek; Political Philosophy — Magistrate’s Courtyard | Visits ordinary family and village spaces, and visits Confucius. |

## 3. Cross-Domain Visitors

These are less frequent visits and cameos, especially as additional Domains become accessible.

| Thinker | Primary home | Scheduled travel stops | Character / reason |
|---|---|---|---|
| **Friedrich Nietzsche** | Aesthetics — Dionysian Amphitheater | Ethics — outside Duty Hall / Stoic Ridge; The World — Roadside Overlook | Visits to stir up trouble. |
| **Arthur Schopenhauer** | Aesthetics — Misery Café | The World — Wayside Inn on gloomy days; Epistemology — Crooked Pint | Reluctant visits, generally under gloomy conditions. |
| **Plato** | Metaphysics — Blueprint Plaza | Political Philosophy — Parliament; The World — Wayside Inn | Pushes ideal blueprints and complains about physical reality. |
| **Hannah Arendt** | Political Philosophy — Public Archive Bench | Ethics — outside Duty Hall; Ethics — Parish Clinic | Visits to contrast obedience with personal judgment. |
| **Mary Wollstonecraft** | Political Philosophy — Pamphlet Press | Ethics — Neighborhood Bookshop | Visits Beauvoir to talk shop. |
| **Simone Weil** | Ethics — Parish Clinic | Political Philosophy — Commons Sawmill; The World | Makes visits beyond her home clinic. |
| **Zhuangzi** | Philosophy of Mind — Butterfly Pavilion | The World — Millbrook Creek Pier; Ethics — Walled Garden | Unexpectedly appears by the water or in the garden. |
| **Ibn Sina** | Philosophy of Mind — Floating Terrace | Logic — Astrolabe Courtyard; Epistemology | Visits for intellectual exchange. |
| **Hypatia** | Logic — Astrolabe Courtyard | Metaphysics; Epistemology | Visits both Domains. |
| **Bertrand Russell** | Logic — Brass Logic Tower | Epistemology — Crooked Pint | Visits Hume to argue logic over pints. |
| **Søren Kierkegaard** | Metaphysics — Cliff Chapel | The World — Roadside Ruins; Aesthetics | Makes quiet visits. |
| **René Descartes** | Philosophy of Mind — Pineal Manor | The World — Wayside Inn; Epistemology | Makes rare visits to a warm stove and to Epistemology. |

## 4. Scheduling Rules

1. **One primary address per Thinker.** The home address is the canonical fallback and must not be replaced by a travel stop.
2. **Travel is explicit.** A Thinker appears at a non-home location only when the schedule or an authored event places them there.
3. **Homebodies stay home.** Do not generate routine travel entries for the Homebodies merely to populate a schedule.
4. **No generic Hub fallback.** If a Thinker has no active travel assignment, resolve them to their primary home address. Do not send them to the Hub by default.
5. **Map identity matters.** Hub, World, and Domain destinations must resolve to their own distinct map IDs and location identifiers.
6. **Authored personality takes priority.** Travel frequency and destinations should express the character notes above; do not randomize visits indiscriminately.
7. **This map defines destinations, not clock times.** Specific days, hours, and schedule windows should be authored in the NPC schedule data rather than inferred from this document.
8. **Do not duplicate residences.** A listed travel stop is a visit location, not another home address.

## 5. Scope

This roster covers the Thinkers and travel behavior listed above. It does not by itself define ordinary NPC schedules, dialogue, encounter outcomes, or the exact time windows for visits. Those belong to their respective systems and authored content.

## 6. Confirmed Primary Address Updates

The following primary addresses are explicitly confirmed by the latest roster update:

- **Socrates:** Epistemology — Agora Steps.
- **Simone de Beauvoir:** Ethics — Neighborhood Bookshop.
- **Simone Weil:** Ethics — Parish Clinic.
- **William James:** Epistemology — Pragmatist Study.

The latest roster pass also resolves the eight previously ambiguous primary-address entries. Each Thinker has one primary address; the travel stops above remain visits, not alternate residences.

**William James travel status:** his home address is confirmed above. No travel destinations or schedule frequency are specified in this travel map, so none should be invented; he remains at the Pragmatist Study unless a later authored schedule or event assigns a visit.
