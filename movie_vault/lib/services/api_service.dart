import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  Future<List<Movie>> getMovies() async {
    final url = Uri.parse('http://192.168.1.10:3000/movies');

    final response = await http.get(url);

    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    final data = jsonDecode(
      response.body,
    ); // right now we getting <list<dynamic>>

    return data.map<Movie>((movie) {
      //data is a list of json Objects
      //maps each item to create a list from movie
      return Movie.fromJson(movie);
    }).toList(); //now we getting <List<Movie>>
  }

  Future<void> updateCollection(String movieId, String collection) async {
    final url = Uri.parse('http://192.168.1.2:3000/movies/$movieId');

    await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'collections': collection == 'none' ? [] : [collection],
      }),
    );
  }

  Future<void> updateStatus(String movieId, String status) async {
    final url = Uri.parse('http://192.168.1.2:3000/movies/$movieId');

    await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );
  }
}
