import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:trackster_desktop/models/genre.dart';
import 'package:trackster_desktop/models/language.dart';
import 'package:trackster_desktop/models/media.dart';
import 'package:trackster_desktop/models/media_status.dart';
import 'package:trackster_desktop/models/person.dart';
import 'package:trackster_desktop/models/streaming_service.dart';
import 'package:trackster_desktop/providers/add_media_provider.dart';
import 'package:trackster_desktop/screens/add_media_screen.dart';

// Serves fixed lookup lists and records what would be saved
class FakeAddMediaProvider extends AddMediaProvider {
  MediaDraft? saved;

  @override
  Future<void> loadOptions() async {
    genres = [Genre(genre_id: 1, genre_name: "Action")];
    languages = [Language(language_id: 1, language_name: "English")];
    streamingServices = [
      StreamingService(streaming_service_id: 2, service_name: "Netflix"),
    ];
    crewRoles = [
      CrewRole(1, "Director"),
      CrewRole(2, "Creator"),
      CrewRole(3, "Actor"),
    ];
    people = [
      Person(person_id: 7, name: "Shawn", last_name: "Levy"),
      Person(person_id: 8, name: "Ryan", last_name: "Reynolds"),
    ];
    allTags = ["superhero", "time travel", "heist"];
    statuses = [
      MediaStatus(media_status_id: 1, status_name: "Released"),
      MediaStatus(media_status_id: 2, status_name: "Upcoming"),
    ];
    notifyListeners();
  }

  @override
  Future<Media> createMedia(MediaDraft draft) async {
    saved = draft;
    return Media(media_id: 1, title: draft.title);
  }
}

Future<FakeAddMediaProvider> pumpScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final provider = FakeAddMediaProvider();
  await tester.pumpWidget(
    ChangeNotifierProvider<AddMediaProvider>.value(
      value: provider,
      child: const MaterialApp(home: AddMediaScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return provider;
}

Finder fieldWithHint(String hint) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.hintText == hint,
);

Future<void> pick<T>(WidgetTester tester, String item) async {
  await tester.tap(find.byType(DropdownButtonFormField<T>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows what is missing instead of saving', (tester) async {
    final provider = await pumpScreen(tester);

    await tester.tap(find.text("Upload"));
    await tester.pumpAndSettle();

    expect(find.text("Title is required"), findsOneWidget);
    expect(find.text("Release date is required"), findsOneWidget);
    expect(find.text("Description is required"), findsOneWidget);
    expect(find.text("Language is required"), findsOneWidget);
    expect(find.text("Streaming service is required"), findsOneWidget);
    expect(find.text("Type is required"), findsOneWidget);
    expect(provider.saved, isNull);
  });

  testWidgets('asks for runtime on movies and season info on TV shows', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.text("Runtime"), findsNothing);

    await pick<MediaType>(tester, "Movie");
    expect(find.text("Runtime"), findsOneWidget);
    expect(find.text("Seasons"), findsNothing);

    await pick<MediaType>(tester, "TV show");
    expect(find.text("Runtime"), findsNothing);
    expect(find.text("Seasons"), findsOneWidget);
    expect(find.text("Episodes"), findsOneWidget);
  });

  testWidgets('rejects a trailer that is not a link', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(fieldWithHint("Add url"), "not a link");
    await tester.tap(find.text("Upload"));
    await tester.pumpAndSettle();

    expect(find.text("Enter a full link, starting with http"), findsOneWidget);
  });
}
