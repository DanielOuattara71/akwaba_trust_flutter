# Akwaba Trust — Flutter App

Application mobile de tourisme patrimonial africain, reconstruite fidèlement depuis le design fourni.

---

## 📁 Arborescence du projet

```
akwaba_trust/
├── pubspec.yaml
├── README.md
└── lib/
    ├── main.dart                          # Entrée de l'app
    ├── theme/
    │   └── app_theme.dart                 # Couleurs, typographies, ThemeData
    ├── models/
    │   └── destination_model.dart         # DestinationModel + AppData (mock)
    ├── screens/
    │   ├── main_shell.dart               # Scaffold root + IndexedStack + nav
    │   ├── home_screen.dart              # Écran Home (scrollable)
    │   └── placeholder_screens.dart      # Explore / Saved / Profile
    └── widgets/
        ├── home_widgets.dart             # Tous les widgets de la Home
        └── bottom_nav_bar.dart           # BottomNavBar custom avec FAB centré
```

---

## 🎨 Design System (`lib/theme/app_theme.dart`)

### Couleurs — `AppColors`
| Variable             | Hex         | Utilisation                          |
|----------------------|-------------|--------------------------------------|
| `primary`            | `#CC3300`   | Rouge-orangé → CTA, icônes actives   |
| `accent`             | `#D4A017`   | Or/ambré → badges, étoiles, dots     |
| `background`         | `#F5F0E8`   | Crème chaude → fond général          |
| `surface`            | `#FFFFFF`   | Cartes, tiles, nav bar               |
| `textPrimary`        | `#1A1A1A`   | Titres principaux                    |
| `textSecondary`      | `#666666`   | Corps de texte                       |
| `textMuted`          | `#999999`   | Descriptions, métadonnées            |
| `historicalGem`      | `#8B6914`   | Tag catégorie historique             |
| `naturalWonder`      | `#2E7D32`   | Tag catégorie nature                 |
| `culturalHeritage`   | `#CC3300`   | Tag catégorie culturel               |

### Typographie — `AppTextStyles`
- **Display/Titres** → `PlayfairDisplay` (Google Fonts)
- **Corps/Labels** → `DM Sans` (Google Fonts)

---

## 📱 Écrans & Widgets

### `MainShell` — `screens/main_shell.dart`
Root scaffold. Gère la navigation globale avec `IndexedStack` pour préserver l'état de chaque onglet.

```dart
int _currentIndex = 0; // Onglet actif
IndexedStack(index: _currentIndex, children: _screens)
AkwabaBottomNavBar(currentIndex: _currentIndex, onTap: _onNavTap)
```

---

### `HomeScreen` — `screens/home_screen.dart`
`SingleChildScrollView` + `Column` avec les sections suivantes :

1. **SectionHeader** "AI Recommended for You" + "See All"
2. **ListView horizontal** → `AiRecommendedCard` × N
3. **SectionHeader** "Trending Hidden Gems"
4. **TrendingGemListTile** × N
5. **LiveVisitorPulseCard**

---

### Widgets — `widgets/home_widgets.dart`

#### `AkwabaAppBar` (PreferredSizeWidget)
```
Row [
  Stack [CircleAvatar + AI badge]
  Column [subtitle "AKWABA TRUST", title "Bonjour, Alex"]
  Spacer
  IconButton search
  Stack [NotifButton + red dot]
]
```

#### `SectionHeader`
```
Row [Icon?, Text title, Spacer, Text "See All"?]
```

#### `AiRecommendedCard`
Card horizontale (300×340px) avec :
- `Image.network` en fond plein
- Gradient overlay `transparent → #CC000000`
- `_LovedBadge` (dot ambré + "LOVED BY X%")
- Bottom overlay: tag catégorie coloré + titre + métadonnées (pays, durée)

#### `TrendingGemListTile`
```
Container [
  Row [
    ClipRRect Image (80×80)
    Column [title, category (colored), description]
    Column [online dot, rating row]
  ]
]
```

#### `LiveVisitorPulseCard`
```
Container [
  Stack [
    Positioned fake map (CustomPaint lines)
    Padding [
      Column [
        "LIVE VISITOR PULSE" label
        Text "1,240 people exploring..."
        _AvatarStack [CircleAvatar×3 + "+1k" badge]
      ]
    ]
  ]
]
```

---

### `AkwabaBottomNavBar` — `widgets/bottom_nav_bar.dart`
```
Row [
  _NavItem(Home)
  _NavItem(Explore)
  Expanded [Center FAB circular primary]
  _NavItem(Saved)
  _NavItem(Profile)
]
```

---

## 📦 Dépendances

```yaml
google_fonts: ^6.1.0          # PlayfairDisplay + DM Sans
cached_network_image: ^3.3.0  # Images réseau avec cache
smooth_page_indicator: ^1.1.0 # Dots pagination (si carousel)
flutter_svg: ^2.0.9           # SVG assets optionnels
```

---

## 🚀 Lancement

```bash
cd akwaba_trust
flutter pub get
flutter run
```

---

## 🗺️ Navigation future (extensions suggérées)

```dart
// go_router recommandé
GoRoute(path: '/destination/:id', builder: (ctx, state) => DestinationDetailScreen(id: state.pathParameters['id']!))
GoRoute(path: '/explore', builder: (ctx, state) => ExploreScreen())
GoRoute(path: '/saved', builder: (ctx, state) => SavedScreen())
GoRoute(path: '/profile', builder: (ctx, state) => ProfileScreen())
```

---

## 🔮 Améliorations suggérées

- **State management** : Riverpod ou Bloc pour les données de destinations
- **API réelle** : Remplacer `AppData` mock par des appels REST
- **Animations** : `Hero` transitions entre cards et détail
- **Maps** : Intégrer `flutter_map` + OpenStreetMap pour la Live Pulse Card
- **Internationalisation** : `flutter_localizations` (FR/EN)
