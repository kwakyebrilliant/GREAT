# GREAT Research Hub - Public Website

A modern, responsive Flutter web application for the GREAT Research Hub, showcasing research outputs, events, news, and team information.

## Features

### Core Functionality
- **Homepage**: Mission, vision, and featured research display
- **Research Outputs**: Browse and download research papers with metadata
- **Events**: View upcoming conferences, workshops, and seminars
- **News & Announcements**: Latest updates and research news
- **Team Profiles**: Meet the research team and their specializations
- **Search**: Global search across all content types
- **Newsletter**: Email subscription for updates

### Technical Features
- **Responsive Design**: Optimized for desktop, tablet, and mobile
- **Dark/Light Theme**: User preference with system detection
- **Accessibility**: WCAG 2.1 AA compliant
- **Performance**: Optimized loading and smooth animations
- **Modern UI**: Clean, professional design with Material 3

## Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Web browser (Chrome, Firefox, Safari, Edge)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd great_research_hub
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run -d chrome
   ```

### Building for Production

1. **Build for web**
   ```bash
   flutter build web
   ```

2. **Deploy the build/web folder to your web server**

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── models/                   # Data models
│   ├── research.dart
│   ├── event.dart
│   ├── news.dart
│   └── team_member.dart
├── providers/                # State management
│   ├── app_state.dart
│   └── theme_provider.dart
├── screens/                  # Main screens
│   └── home_screen.dart
├── widgets/                  # Reusable UI components
│   ├── app_bar.dart
│   ├── app_drawer.dart
│   ├── search_bar.dart
│   ├── hero_section.dart
│   ├── featured_research.dart
│   ├── upcoming_events.dart
│   ├── latest_news.dart
│   ├── statistics_section.dart
│   ├── newsletter_signup.dart
│   └── footer.dart
└── utils/                    # Utilities and constants
    ├── app_colors.dart
    └── app_theme.dart
```

## Dependencies

### Core Dependencies
- `flutter`: Flutter framework
- `provider`: State management
- `google_fonts`: Typography
- `flutter_animate`: Animations

### UI Dependencies
- `cached_network_image`: Image caching
- `flutter_html`: HTML rendering
- `flutter_staggered_grid_view`: Grid layouts
- `shimmer`: Loading animations

### Utility Dependencies
- `http`: HTTP requests
- `url_launcher`: External links
- `intl`: Internationalization
- `shared_preferences`: Local storage

## Configuration

### Theme Customization
Edit `lib/utils/app_colors.dart` and `lib/utils/app_theme.dart` to customize:
- Color scheme
- Typography
- Component styles
- Dark/light theme variants

### Content Management
The app uses mock data in `lib/providers/app_state.dart`. To integrate with a real backend:
1. Replace mock data with API calls
2. Update the data models as needed
3. Implement proper error handling

## Features Implementation

### Search Functionality
- Global search across research, news, and events
- Real-time search suggestions
- Filter by content type

### Responsive Design
- Mobile-first approach
- Breakpoints for different screen sizes
- Adaptive layouts and components

### Accessibility
- Semantic HTML structure
- Keyboard navigation support
- Screen reader compatibility
- High contrast support

## Performance Optimizations

- Lazy loading of images
- Efficient state management
- Minimal rebuilds with Provider
- Optimized animations
- Code splitting for better loading

## Browser Support

- Chrome 90+
- Firefox 88+
- Safari 14+
- Edge 90+

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and linting
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please contact:
- Email: info@greatresearch.org
- Website: https://greatresearch.org

## Acknowledgments

- Flutter team for the excellent framework
- Material Design for UI guidelines
- Open source community for various packages






