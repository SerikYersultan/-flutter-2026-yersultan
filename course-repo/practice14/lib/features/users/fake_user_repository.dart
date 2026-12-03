import '../../core/api/api_exception.dart';
import 'address.dart';
import 'geo.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_result.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  bool fail;
  final Duration delay;
  final _users = [
    _sample(1, 'Leanne Graham', 'Gwenborough'),
    _sample(2, 'Ervin Howell', 'Wisokyburgh'),
  ];

  static User _sample(int id, String name, String city) => User(
    id: id,
    name: name,
    username: 'user$id',
    email: 'user$id@example.com',
    phone: '+1 555 010$id',
    website: 'example.com',
    address: Address(
      street: 'Main Street',
      suite: '1',
      city: city,
      zipcode: '10000',
      geo: const Geo(lat: -37.3159, lng: 81.1496),
    ),
    company: (name: 'Example', catchPhrase: 'Welcome'),
    companyBs: '',
  );

  Future<void> _wait() async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    return (items: List<User>.unmodifiable(_users), fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    await _wait();
    for (final user in _users) {
      if (user.id == id) return user;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    final user = User.fromJson({...draft.toJson(), 'id': _users.length + 1});
    _users.insert(0, user);
    return user;
  }
}
