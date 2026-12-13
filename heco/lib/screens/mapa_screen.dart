import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../app/app_colors.dart';
import '../models/contentor.dart';
import '../models/estado_contentor.dart';
import '../models/municipio.dart';
import '../services/api_service.dart';
import '../services/localizacao.dart';
import '../widgets/marcador_contentor.dart';
import '../widgets/mensagem_com_botao.dart';
import 'container_detail_screen.dart';
import 'qr_scanner_screen.dart';

class _DadosMapa {
  final Municipio municipio;
  final List<Contentor> contentores;
  final List<String> tipos;
  final Map<EstadoContentor, BitmapDescriptor> marcadores;
  final LatLng? posicao;

  const _DadosMapa(
    this.municipio,
    this.contentores,
    this.tipos,
    this.marcadores,
    this.posicao,
  );
}

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  late Future<_DadosMapa> _futuro;
  String? _tipo; // filtro por tipo de resíduo (null = todos)

  @override
  void initState() {
    super.initState();
    _futuro = _carregar();
  }

  Future<LatLng?> _posicaoSeDisponivel() async {
    try {
      final p = await Localizacao.atual();
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      return null; // o mapa funciona sem localização
    }
  }

  Future<_DadosMapa> _carregar() async {
    final municipios = await Api.listarMunicipios();
    final posicao = await _posicaoSeDisponivel();
    // Mostra o município onde o utilizador está; se não estiver em nenhum, o primeiro.
    final municipio = posicao == null
        ? municipios.first
        : municipios.firstWhere(
            (m) => m.contem(posicao.latitude, posicao.longitude),
            orElse: () => municipios.first,
          );
    final contentores = await Api.listarContentores(municipio.id, tipo: _tipo);
    final tipos = await Api.listarTipos(municipio.id);
    final marcadores = await carregarMarcadores();
    return _DadosMapa(municipio, contentores, tipos, marcadores, posicao);
  }

  void _recarregar() {
    setState(() => _futuro = _carregar());
  }

  void _filtrar(String? tipo) {
    _tipo = tipo;
    _recarregar();
  }

  Future<void> _abrirDetalhe(Contentor contentor) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ContainerDetailScreen(contentor: contentor),
      ),
    );
    if (mounted) _recarregar();
  }

  Future<void> _lerQr() async {
    final contentor = await Navigator.of(context).push<Contentor>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (contentor != null && mounted) await _abrirDetalhe(contentor);
  }

  // Gestor municipal e administrador: registar um contentor onde estão.
  Future<void> _adicionarContentor(Municipio municipio) async {
    final controlador = TextEditingController();
    final tipo = await showDialog<String>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('Novo contentor aqui'),
        content: TextField(
          controller: controlador,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Tipo de resíduo',
            hintText: 'Ex.: Embalagens',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogo).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogo).pop(controlador.text.trim()),
            child: const Text('Criar'),
          ),
        ],
      ),
    );
    if (tipo == null || tipo.isEmpty || !mounted) return;
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      final p = await Localizacao.atual();
      final novo = await Api.criarContentor(
        municipioId: municipio.id,
        tipo: tipo,
        latitude: p.latitude,
        longitude: p.longitude,
      );
      mensageiro.showSnackBar(
        SnackBar(content: Text('Contentor ${novo.codigo} criado.')),
      );
      _recarregar();
    } on LocalizacaoException catch (e) {
      mensageiro.showSnackBar(SnackBar(content: Text(e.mensagem)));
    } on ApiException catch (e) {
      mensageiro.showSnackBar(SnackBar(content: Text(e.mensagem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DadosMapa>(
      future: _futuro,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return MensagemComBotao(
            icone: Icons.cloud_off,
            mensagem: snapshot.error is ApiException
                ? (snapshot.error as ApiException).mensagem
                : 'Não foi possível carregar o mapa.',
            textoBotao: 'Tentar de novo',
            onPressed: _recarregar,
          );
        }
        return _construirMapa(snapshot.data!);
      },
    );
  }

  Widget _filtros(List<String> tipos) {
    Widget chip(String texto, String? valor) {
      final ativo = _tipo == valor;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(texto),
          selected: ativo,
          onSelected: (_) => _filtrar(valor),
          backgroundColor: Colors.white,
          selectedColor: AppColors.softGreen,
          labelStyle: TextStyle(
            fontWeight: ativo ? FontWeight.w700 : FontWeight.w500,
            color: ativo ? AppColors.primary : AppColors.label,
          ),
          side: const BorderSide(color: AppColors.border),
        ),
      );
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          chip('Todos', null),
          for (final tipo in tipos) chip(tipo, tipo),
        ],
      ),
    );
  }

  Widget _construirMapa(_DadosMapa dados) {
    final area = dados.municipio.area;
    final dentro = dados.posicao != null &&
        dados.municipio.contem(dados.posicao!.latitude, dados.posicao!.longitude);
    final centro = dentro
        ? dados.posicao!
        : LatLng(
            (area.southwest.latitude + area.northeast.latitude) / 2,
            (area.southwest.longitude + area.northeast.longitude) / 2,
          );

    final marcadores = dados.contentores.map((contentor) {
      return Marker(
        markerId: MarkerId('contentor-${contentor.id}'),
        position: LatLng(contentor.latitude, contentor.longitude),
        icon: dados.marcadores[contentor.estado]!,
        anchor: const Offset(0.5, 1),
        onTap: () => _abrirDetalhe(contentor),
      );
    }).toSet();

    final poligono = Polygon(
      polygonId: const PolygonId('limite'),
      points: dados.municipio.limite,
      strokeColor: AppColors.primary,
      strokeWidth: 3,
      fillColor: AppColors.primary.withValues(alpha: 0.08),
    );

    final cheios = dados.contentores
        .where((c) => c.estado == EstadoContentor.cheio)
        .length;
    final fazRecolha = Api.utilizador?.fazRecolha ?? false;
    final tipoUtilizador = Api.utilizador?.tipo;
    final gere = tipoUtilizador == 'gestor municipal' ||
        tipoUtilizador == 'administrador';

    return Stack(
      children: [
        GoogleMap(
          mapId: '',
          initialCameraPosition: CameraPosition(target: centro, zoom: 16),
          cameraTargetBounds: CameraTargetBounds(area),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 19),
          polygons: {poligono},
          markers: marcadores,
          zoomControlsEnabled: false,
          mapToolbarEnabled: false,
          compassEnabled: false,
          myLocationEnabled: dados.posicao != null,
          myLocationButtonEnabled: false,
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 8),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                dados.municipio.nome,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.label,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (tipoUtilizador != null && tipoUtilizador.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(color: Color(0x22000000), blurRadius: 8),
                          ],
                        ),
                        child: Text(
                          _capitalizarCadaPalavra(tipoUtilizador),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.label,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _filtros(dados.tipos),
                if (fazRecolha && cheios > 0) ...[
                  const SizedBox(height: 8),
                  _Aviso(
                    icone: Icons.error_outline,
                    cor: EstadoContentor.cheio.cor,
                    fundo: EstadoContentor.cheio.corSuave,
                    texto: cheios == 1
                        ? '1 contentor cheio na sua zona'
                        : '$cheios contentores cheios na sua zona',
                  ),
                ],
                if (dados.contentores.isEmpty) ...[
                  const SizedBox(height: 8),
                  _Aviso(
                    icone: Icons.info_outline,
                    cor: AppColors.textSecondary,
                    fundo: Colors.white,
                    texto: _tipo == null
                        ? 'Não há contentores registados nesta zona.'
                        : 'Não há contentores de $_tipo nesta zona.',
                  ),
                ],
              ],
            ),
          ),
        ),
        const Positioned(left: 16, bottom: 16, child: _Legenda()),
        Positioned(
          right: 16,
          bottom: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (gere) ...[
                FloatingActionButton.small(
                  heroTag: 'novo-contentor',
                  tooltip: 'Adicionar contentor aqui',
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: () => _adicionarContentor(dados.municipio),
                  child: const Icon(Icons.add_location_alt_outlined),
                ),
                const SizedBox(height: 12),
              ],
              FloatingActionButton.extended(
                heroTag: 'ler-qr',
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                onPressed: _lerQr,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Ler QR'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _capitalizarCadaPalavra(String texto) {
    if (texto.isEmpty) return '';
    return texto
        .split(' ')
        .map((palavra) {
          if (palavra.isEmpty) return '';
          return palavra[0].toUpperCase() + palavra.substring(1).toLowerCase();
        })
        .join(' ');
  }
}

class _Aviso extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final Color fundo;
  final String texto;

  const _Aviso({
    required this.icone,
    required this.cor,
    required this.fundo,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: cor),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legenda extends StatelessWidget {
  const _Legenda();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final estado in EstadoContentor.values) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: estado.cor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(estado.rotulo, style: const TextStyle(fontSize: 12)),
              ],
            ),
            if (estado != EstadoContentor.values.last)
              const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
