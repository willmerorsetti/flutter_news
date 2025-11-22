import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:newsapp/src/models/category_model.dart';
import 'package:newsapp/src/models/news_models.dart';
import 'package:http/http.dart' as http;


final _URL_NEWS = 'https://newsapi.org/v2';
final _APIKEY   = '431a2b39236d43baaafbf67530faa12d';

class NewsService with ChangeNotifier {

  List<Article> headlines = [];
  String _selectedCategory = 'business';

  bool _isLoading = true;

  List<Category> categories = [
    Category( FontAwesomeIcons.building, 'business'  ),
    Category( FontAwesomeIcons.tv, 'entertainment'  ),
    Category( FontAwesomeIcons.addressCard, 'general'  ),
    Category( FontAwesomeIcons.headSideVirus, 'health'  ),
    Category( FontAwesomeIcons.vials, 'science'  ),
    Category( FontAwesomeIcons.volleyballBall, 'sports'  ),
    Category( FontAwesomeIcons.memory, 'technology'  ),
  ];

  Map<String, List<Article>> categoryArticles = {};


      
  NewsService() {
    this.getTopHeadlines();

    categories.forEach( (item) {
      this.categoryArticles[item.name] = <Article>[];
    });

    this.getArticlesByCategory( this._selectedCategory );
  }

  bool get isLoading => this._isLoading;


  String get selectedCategory => this._selectedCategory;
  set selectedCategory( String valor ) {
    this._selectedCategory = valor;

    // Debug: mostrar la categoría seleccionada cuando cambia
    print('[NewsService] selectedCategory set: $valor');

    this._isLoading = true;
    this.getArticlesByCategory( valor );
    notifyListeners();
  }
  
  List<Article> get getArticulosCategoriaSeleccionada => this.categoryArticles[ this.selectedCategory ]!;



  getTopHeadlines() async {
    // Debug: obtener titulares principales (sin categoría)
        final url ='$_URL_NEWS/top-headlines?apiKey=$_APIKEY&country=us';
        print('[NewsService] fetchTopHeadlines -> $url');
        final resp = await http.get(Uri.parse(url));

        print('[NewsService] top-headlines status: ${resp.statusCode}');
        // opcional: imprimir cuerpo completo si status != 200
        if (resp.statusCode != 200) {
          print('[NewsService] top-headlines body: ${resp.body}');
        }

        final newsResponse = newsResponseFromJson( resp.body );

        this.headlines.addAll( newsResponse.articles ?? <Article>[] );
        notifyListeners();
  }

  getArticlesByCategory( String category ) async {

      if ( (this.categoryArticles[category]?.length ?? 0) > 0 ) {
        this._isLoading = false;
        notifyListeners();
        return this.categoryArticles[category];
      }

      final url ='$_URL_NEWS/top-headlines?apiKey=$_APIKEY&country=us&category=$category';
      print('[NewsService] fetchByCategory -> $url');
      final resp = await http.get(Uri.parse(url));

      print('[NewsService] category=$category status: ${resp.statusCode}');
      if (resp.statusCode != 200) {
        print('[NewsService] category=$category body: ${resp.body}');
      }

      final newsResponse = newsResponseFromJson( resp.body );

      this.categoryArticles[category]?.addAll( newsResponse.articles ?? <Article>[] );

      this._isLoading = false;
      notifyListeners();

  }


}




