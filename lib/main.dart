import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MoviesApp());
}

class MoviesApp extends StatelessWidget {
  const MoviesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Movies',
      theme: ThemeData(
        scaffoldBackgroundColor: _AppColors.background,
        textTheme: GoogleFonts.poppinsTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: _AppColors.accent),
        useMaterial3: true,
      ),
      home: const ExplorePage(),
    );
  }
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  int selectedDayIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            const _SearchBar(),
            const SizedBox(height: 24),
            Text(
              'Explore',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: _AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            Text(
              'Top Movies',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: _AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 34,
                  ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  final day = weekDays[index];
                  final isSelected = index == selectedDayIndex;
                  return DayChip(
                    label: day.label,
                    dayNumber: day.dayNumber,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        selectedDayIndex = index;
                      });
                    },
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemCount: weekDays.length,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featuredMovies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final movie = featuredMovies[index];
                  return MoviePosterCard(
                    movie: movie,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MovieDetailPage(
                            movies: featuredMovies,
                            initialIndex: index,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Trailers',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: trailers.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final trailer = trailers[index];
                  return TrailerCard(data: trailer);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MovieDetailPage extends StatefulWidget {
  const MovieDetailPage({
    super.key,
    required this.movies,
    this.initialIndex = 0,
  });

  final List<Movie> movies;
  final int initialIndex;

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  late final PageController controller =
      PageController(initialPage: widget.initialIndex);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AppColors.background,
      body: SafeArea(
        child: PageView.builder(
          controller: controller,
          itemCount: widget.movies.length,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final movie = widget.movies[index];
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: MovieDetailContent(
                movie: movie,
                onBack: () => Navigator.of(context).pop(),
              ),
            );
          },
        ),
      ),
    );
  }
}

class MovieDetailContent extends StatelessWidget {
  const MovieDetailContent({
    super.key,
    required this.movie,
    required this.onBack,
  });

  final Movie movie;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: AspectRatio(
                aspectRatio: 0.72,
                child: movie.detailImageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: movie.detailImageUrl,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        movie.detailImageUrl,
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: _CircleIconButton(
                icon: Icons.arrow_back,
                onPressed: onBack,
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: -80,
              child: MovieInfoCard(movie: movie),
            ),
          ],
        ),
        const SizedBox(height: 120),
        Text(
          'Plot Summary',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 12),
        Text(
          movie.plot,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: _AppColors.mutedText,
                height: 1.5,
              ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: movie.genres
              .map((genre) => GenreChip(label: genre))
              .toList(),
        ),
        const SizedBox(height: 32),
        Text(
          'Cast',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 110,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: movie.cast.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final cast = movie.cast[index];
              return CastAvatar(member: cast);
            },
          ),
        ),
      ],
    );
  }
}

class MovieInfoCard extends StatelessWidget {
  const MovieInfoCard({super.key, required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [_AppShadows.neumorphic],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  movie.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: _AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFC857),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'IMDb',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F1F1F),
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              final filled = movie.rating > index;
              return Icon(
                filled ? Icons.star_rounded : Icons.star_border_rounded,
                color: filled
                    ? const Color(0xFFFFC857)
                    : Colors.grey.withValues(alpha: 0.4),
                size: 20,
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MovieMetaItem(title: 'Year', value: movie.year),
              MovieMetaItem(title: 'Type', value: movie.type),
              MovieMetaItem(title: 'Hour', value: movie.duration),
              MovieMetaItem(title: 'Director', value: movie.director),
            ],
          ),
        ],
      ),
    );
  }
}

class MovieMetaItem extends StatelessWidget {
  const MovieMetaItem({super.key, required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: _AppColors.mutedText,
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.label,
    required this.dayNumber,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String dayNumber;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background =
        isSelected ? _AppColors.accent : Colors.white;
    final foreground =
        isSelected ? Colors.white : _AppColors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [_AppShadows.neumorphic],
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: foreground.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              dayNumber,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    super.key,
    required this.movie,
    required this.onTap,
  });

  final Movie movie;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [_AppShadows.neumorphic],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: movie.posterUrl.startsWith('http')
              ? CachedNetworkImage(
                  imageUrl: movie.posterUrl,
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  movie.posterUrl,
                  fit: BoxFit.cover,
                ),
        ),
      ),
    );
  }
}

class TrailerCard extends StatelessWidget {
  const TrailerCard({super.key, required this.data});

  final TrailerData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [_AppShadows.neumorphic],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: CachedNetworkImage(
              imageUrl: data.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: 12,
            bottom: 12,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: const [_AppShadows.neumorphic],
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                color: _AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GenreChip extends StatelessWidget {
  const GenreChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [_AppShadows.neumorphic],
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class CastAvatar extends StatelessWidget {
  const CastAvatar({super.key, required this.member});

  final CastMember member;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [_AppShadows.neumorphic],
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: member.imageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 80,
          child: Text(
            member.name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [_AppShadows.neumorphic],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search',
                border: InputBorder.none,
                hintStyle: TextStyle(
                  color: _AppColors.mutedText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          Icon(
            Icons.search,
            color: _AppColors.accent,
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [_AppShadows.neumorphic],
        ),
        child: Icon(
          icon,
          color: _AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _AppColors {
  static const background = Color(0xFFFFFFFF);
  static const accent = Color(0xFFF63A5F);
  static const textPrimary = Color(0xFF1E1E2C);
  static const mutedText = Color(0xFF8A8A9D);
}

class _AppShadows {
  static const neumorphic = BoxShadow(
    color: Colors.black12,
    blurRadius: 20,
    offset: Offset(0, 10),
  );
}

class DayChipData {
  const DayChipData({required this.label, required this.dayNumber});

  final String label;
  final String dayNumber;
}

const weekDays = [
  DayChipData(label: 'Th', dayNumber: '15'),
  DayChipData(label: 'Fri', dayNumber: '16'),
  DayChipData(label: 'Sat', dayNumber: '17'),
  DayChipData(label: 'Sun', dayNumber: '18'),
  DayChipData(label: 'Mon', dayNumber: '19'),
  DayChipData(label: 'Tue', dayNumber: '20'),
];

class TrailerData {
  const TrailerData({required this.imageUrl});

  final String imageUrl;
}

const trailers = [
  TrailerData(
    imageUrl:
        'https://images.unsplash.com/photo-1502134249126-9f3755a50d78?auto=format&fit=crop&w=800&q=80',
  ),
  TrailerData(
    imageUrl:
        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=800&q=80',
  ),
  TrailerData(
    imageUrl:
        'https://images.unsplash.com/photo-1495567720989-cebdbdd97913?auto=format&fit=crop&w=800&q=80',
  ),
  TrailerData(
    imageUrl:
        'https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=800&q=80',
  ),
];

class Movie {
  const Movie({
    required this.title,
    required this.year,
    required this.type,
    required this.duration,
    required this.director,
    required this.posterUrl,
    required this.detailImageUrl,
    required this.plot,
    required this.genres,
    required this.cast,
    required this.rating,
  });

  final String title;
  final String year;
  final String type;
  final String duration;
  final String director;
  final double rating;
  final String posterUrl;
  final String detailImageUrl;
  final String plot;
  final List<String> genres;
  final List<CastMember> cast;
}

class CastMember {
  const CastMember({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;
}

const featuredMovies = [
  Movie(
    title: 'HER',
    year: '2013',
    type: 'Drama',
    duration: '2h 6min',
    director: 'Spike Jonze',
    rating: 4.0,
    posterUrl: 'assets/images/posters/her.jpg',
    detailImageUrl: 'assets/images/posters/her.jpg',
    plot:
        'In a near future, a lonely writer develops an unlikely relationship with an operating system designed to meet his every need.',
    genres: ['Drama', 'Romance', 'Thriller', 'Sci-Fi'],
    cast: [
      CastMember(
        name: 'Joaquin Phoenix',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/d/dc/Joaquin_Phoenix-64908_%28cropped%29.jpg/250px-Joaquin_Phoenix-64908_%28cropped%29.jpg',
      ),
      CastMember(
        name: 'Spike Jonze',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/0/09/Spike_Jonze_Her_Premiere_NYFF_2013_%28cropped%29.jpg/250px-Spike_Jonze_Her_Premiere_NYFF_2013_%28cropped%29.jpg',
      ),
      CastMember(
        name: 'Scarlett Johansson',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/a/ad/Scarlett_Johansson-8588.jpg/250px-Scarlett_Johansson-8588.jpg',
      ),
      CastMember(
        name: 'Rooney Mara',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c6/Rooney_Mara_at_Berlinale_2024-3.jpg/250px-Rooney_Mara_at_Berlinale_2024-3.jpg',
      ),
      CastMember(
        name: 'Amy Adams',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/1/12/Amy_Adams_UK_Nocturnal_Animals_Premiere_%28cropped%29.jpg/250px-Amy_Adams_UK_Nocturnal_Animals_Premiere_%28cropped%29.jpg',
      ),
    ],
  ),
  Movie(
    title: 'The Irishman',
    year: '2019',
    type: 'Crime',
    duration: '3h 29min',
    director: 'Martin Scorsese',
    rating: 4.0,
    posterUrl: 'assets/images/posters/the-irishman.jpg',
    detailImageUrl: 'assets/images/posters/the-irishman.jpg',
    plot:
        'Frank Sheeran reflects on the secrets he kept while working as a hitman for the Bufalino crime family through decades of American history.',
    genres: ['Crime', 'Drama', 'History'],
    cast: [
      CastMember(
        name: 'Robert De Niro',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Robert_de_Niro_Cannes_Film_Festival_%283x4_cropped%29.jpg/250px-Robert_de_Niro_Cannes_Film_Festival_%283x4_cropped%29.jpg',
      ),
      CastMember(
        name: 'Al Pacino',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3e/Al_Pacino_2016_%2830401544240%29.jpg/250px-Al_Pacino_2016_%2830401544240%29.jpg',
      ),
      CastMember(
        name: 'Joe Pesci',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/3/37/JoePesci-2009.jpg/250px-JoePesci-2009.jpg',
      ),
      CastMember(
        name: 'Anna Paquin',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/AnnaPaquinToronto2018.jpg/250px-AnnaPaquinToronto2018.jpg',
      ),
    ],
  ),
  Movie(
    title: '¿Qué Pasó Ayer?',
    year: '2009',
    type: 'Comedy',
    duration: '1h 40min',
    director: 'Todd Phillips',
    rating: 4.0,
    posterUrl: 'assets/images/posters/quepasoayer.jpg',
    detailImageUrl: 'assets/images/posters/quepasoayer.jpg',
    plot:
        'Three friends wake up from a bachelor party in Las Vegas with no memory of the previous night and the bachelor missing.',
    genres: ['Comedy', 'Adventure'],
    cast: [
      CastMember(
        name: 'Bradley Cooper',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/4/41/Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg/250px-Bradley_Cooper_Is_This_Thing_On-41_%28cropped%29.jpg',
      ),
      CastMember(
        name: 'Ed Helms',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/c/ca/Ed_Helms_-_SNAFU.jpg/250px-Ed_Helms_-_SNAFU.jpg',
      ),
      CastMember(
        name: 'Zach Galifianakis',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e7/Zach_Galifianakis_2012_%28cropped%29.jpg/250px-Zach_Galifianakis_2012_%28cropped%29.jpg',
      ),
      CastMember(
        name: 'Justin Bartha',
        imageUrl:
            'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f1/Justin_Bartha_%2829222848092%29.jpg/250px-Justin_Bartha_%2829222848092%29.jpg',
      ),
    ],
  ),
];
