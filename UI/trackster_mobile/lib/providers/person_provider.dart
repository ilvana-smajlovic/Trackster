import 'package:trackster_mobile/providers/base_provider.dart';

import '../models/person.dart';

class PersonProvider extends BaseProvider<Person> {
  List<Person> people = [];
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  PersonProvider() : super("Person");

  @override
  Person fromJson(data) {
    return Person.fromJson(data);
  }

  Future<Person> getPersonById(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      Person person = await super.getById("GetById", id);

      return person;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
