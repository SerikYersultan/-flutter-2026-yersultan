import 'api_exception.dart';

String apiMessage(ApiException error) => switch (error) {
  NoConnectionException() => 'No connection',
  UnauthorizedException() => 'Your session has expired. Sign in again.',
  NotFoundException() => 'This item is gone. Go back and refresh the list.',
  ServerException(:final status) => 'Server error ($status)',
  ClientException(:final status) => 'Request failed ($status)',
  BadResponseException() => 'The server response could not be read.',
};
