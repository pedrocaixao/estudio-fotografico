class Sessao {
  final int? id;
  final String cliente;
  final String tipo;
  final double valor;

  Sessao({this.id, required this.cliente, required this.tipo, required this.valor});

  factory Sessao.fromJson(Map<String, dynamic> json) => Sessao(
        id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
        cliente: '${json['cliente'] ?? ''}',
        tipo: '${json['tipo'] ?? ''}',
        valor: (json['valor'] is num)
            ? (json['valor'] as num).toDouble()
            : double.tryParse('${json['valor']}') ?? 0.0,
      );

  /// Corpo de POST/PUT (o id vai na URL, não no corpo).
  Map<String, dynamic> toJson() => {
        'cliente': cliente,
        'tipo': tipo,
        'valor': valor,
      };
}
