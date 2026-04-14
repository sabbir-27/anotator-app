class QA {
  String id;
  String question;
  String context;

  String type = "factoid"; 
  String answerability = ""; 
  String goldEvidenceType = "";

  dynamic answer; 
  String evidenceAlignment = "";
  
  String annotatorName = ""; 
  String annotatorId = ""; 

  QA({
    required this.id,
    required this.question,
    required this.context,
    this.answer,
    this.annotatorName = "",
    this.annotatorId = "",
  });

  factory QA.fromJson(Map<String, dynamic> json) {
    return QA(
      id: (json['id'] ?? json['_id'])?.toString() ?? '',
      question: json['question'] ?? '',
      context: json['context'] ?? '',
      answer: json['answer'],
      annotatorName: json['annotator_name'] ?? '',
      annotatorId: json['annotator_id'] ?? '',
    )..type = json['type'] ?? 'factoid'
     ..answerability = json['answerability'] ?? ''
     ..goldEvidenceType = json['gold_evidence_type'] ?? ''
     ..evidenceAlignment = (json['model_output'] is Map) 
         ? (json['model_output']['evidence_alignment'] ?? '') 
         : '';
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "annotator_name": annotatorName,
      "annotator_id": annotatorId,
      "type": type,
      "question": question,
      "context": context,
      "answerability": answerability,
      "gold_evidence_type": goldEvidenceType,
      "answer": answer,
      "model_output": {
        "evidence_alignment": evidenceAlignment
      }
    };
  }
}
