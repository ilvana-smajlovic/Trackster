import 'package:trackster_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:trackster_mobile/providers/base_provider.dart';
import 'package:trackster_mobile/providers/person_provider.dart';

import 'models/person.dart';

import 'package:intl/intl.dart';

class ActorProfileScreen extends StatefulWidget {
  final int person_id;

  const ActorProfileScreen({super.key, required this.person_id});

  @override
  _ActorProfileScreenState createState() => _ActorProfileScreenState();
}

class _ActorProfileScreenState extends State<ActorProfileScreen> {
  bool _isLoading = true;
  Person? _person;

  @override
  void initState() {
    super.initState();
    _fetchPersonData();
  }

  Future<void> _fetchPersonData() async {
    final personProvider = context.read<PersonProvider>();
    final fetchedPerson = await personProvider.getPersonById(widget.person_id);

    setState(() {
      _person = fetchedPerson;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF81689D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF81689D),
        title: Text(
          context.l10n.actorProfile,
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _person == null
          ? Center(child: Text(context.l10n.actorNotFound))
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER IMAGE
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Image.network(
                        apiImageUrl(_person!.picture) ?? '',
                        headers: imageHeaders(
                          apiImageUrl(_person!.picture) ?? '',
                        ),
                        width: double.infinity,
                        height: 250,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Placeholder(fallbackHeight: 250),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// CONTENT
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// NAME
                        Text(
                          "${_person!.name ?? context.l10n.unknown} ${_person!.last_name ?? ""}",
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        /// BIRTHDAY
                        if (_person!.birthday != null)
                          Text(
                            context.l10n.born(
                              DateFormat(
                                'd MMMM y',
                                Localizations.localeOf(context).languageCode,
                              ).format(_person!.birthday!),
                            ),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade300,
                            ),
                          ),

                        const SizedBox(height: 16),

                        /// BIOGRAPHY CARD
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.biography,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _person!.biography ?? context.l10n.noBiography,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
