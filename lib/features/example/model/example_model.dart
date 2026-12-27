class ExampleResponse {
  final bool? success;
  final List<ExampleModel> examples;

  ExampleResponse({this.success, this.examples = const []});

  factory ExampleResponse.fromJson(Map<String, dynamic> json) =>
      ExampleResponse(
        success: json["success"],
        examples: json["data"] == null
            ? []
            : List<ExampleModel>.from(
                json["data"].map((x) => ExampleModel.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": examples.map((x) => x.toJson()).toList(),
      };
}

class ExampleModel {
  final int? id;
  final String? title;

  ExampleModel({this.id, this.title});

  factory ExampleModel.fromJson(Map<String, dynamic> json) =>
      ExampleModel(id: json["id"], title: json["title"]);

  Map<String, dynamic> toJson() => {"id": id, "title": title};
}
