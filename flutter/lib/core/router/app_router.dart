import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/selecionar_empresa_screen.dart';
import '../../features/mfa/screens/mfa_pendente_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/dashboard/screens/preco_anp_detalhe_screen.dart';
import '../../features/assistente/screens/assistente_screen.dart';
import '../../features/assinatura/screens/assinatura_cliente_screen.dart';
import '../../features/avaliacao/screens/avaliacao_screen.dart';
import '../../features/financeiro/screens/financeiro_screen.dart';
import '../../features/financeiro/screens/fatura_detalhe_screen.dart';
import '../../features/financeiro/screens/ciclo_aberto_detalhe_screen.dart'
    show CicloAbertoClienteDetalheScreen;
import '../../features/financeiro/screens/posto_cobranca_detalhe_screen.dart';
import '../../features/inteligencia_rede/screens/inteligencia_rede_screen.dart';
import '../../features/posto/screens/posto_home_screen.dart';
import '../../features/posto/screens/posto_dashboard_screen.dart';
import '../../features/posto/screens/meu_posto_screen.dart';
import '../../features/posto/screens/negociacoes_screen.dart';
import '../../features/posto/screens/negociacao_detalhe_screen.dart';
import '../../features/posto/screens/criar_negociacao_screen.dart';
import '../../features/posto/screens/abastecimentos_posto_screen.dart';
import '../../features/posto/screens/abastecimento_detalhe_screen.dart';
import '../../features/posto/screens/clientes_posto_screen.dart';
import '../../features/posto/screens/pre_pedidos_posto_screen.dart';
import '../../features/posto/screens/cliente_posto_detalhe_screen.dart';
import '../../features/posto/screens/fatura_posto_detalhe_screen.dart';
import '../../features/posto/screens/ciclo_aberto_detalhe_screen.dart';
import '../../features/posto/screens/precos_posto_screen.dart';
import '../../features/posto/screens/rede_postos_screen.dart';
import '../../features/posto/screens/nova_rede_screen.dart';
import '../../features/posto/screens/assistente_screen.dart';
import '../../features/posto/screens/assinatura_screen.dart';
import '../../features/posto/screens/avaliar_screen.dart';
import '../../features/posto/screens/financeiro_posto_screen.dart';
import '../../features/posto/screens/lgpd_screen.dart';
import '../../features/posto/screens/meus_dados_screen.dart';
import '../../features/posto/screens/documentos_screen.dart';
import '../../features/posto/screens/usuarios_screen.dart';
import '../../features/posto/screens/usuario_novo_screen.dart';
import '../../features/posto/screens/usuario_editar_screen.dart';
import '../../features/usuarios/screens/usuarios_cliente_screen.dart';
import '../../features/usuarios/screens/usuario_novo_cliente_screen.dart';
import '../../features/motoristas/screens/motoristas_screen.dart';
import '../../features/motoristas/screens/motorista_novo_screen.dart';
import '../../features/motoristas/screens/motorista_editar_screen.dart';
import '../../features/acoes_sugeridas/screens/acoes_sugeridas_screen.dart';
import '../../features/combustivel_ideal/screens/combustivel_ideal_screen.dart';
import '../../features/pegada_carbono/screens/pegada_carbono_screen.dart';
import '../../features/relatorios/screens/relatorios_screen.dart';
import '../../features/permissoes/screens/permissoes_screen.dart';
import '../../features/configuracoes_sistema/screens/configuracoes_sistema_screen.dart';
import '../../features/avaliacoes_admin/screens/avaliacoes_admin_screen.dart';
import '../../features/assinaturas_admin/screens/assinaturas_admin_screen.dart';
import '../../features/documentos_empresas_admin/screens/documentos_empresas_lista_screen.dart';
import '../../features/documentos_empresas_admin/screens/documentos_empresa_detalhe_screen.dart';
import '../../features/rede_postos_admin/screens/redes_postos_admin_lista_screen.dart';
import '../../features/rede_postos_admin/screens/rede_posto_admin_detalhe_screen.dart';
import '../../features/rede_postos_admin/screens/nova_rede_admin_screen.dart';
import '../../features/postos_duplicados/screens/postos_duplicados_screen.dart';
import '../../features/grupo_economico_admin/screens/grupos_economicos_admin_lista_screen.dart';
import '../../features/grupo_economico_admin/screens/grupo_economico_admin_detalhe_screen.dart';
import '../../features/grupo_economico_admin/screens/novo_grupo_economico_admin_screen.dart';
import '../../features/clientes_admin/screens/clientes_admin_lista_screen.dart';
import '../../features/manutencao_preditiva/screens/manutencao_preditiva_screen.dart';
import '../../features/manutencao_preditiva/screens/manutencao_preditiva_detalhe_screen.dart';
import '../../features/estoque_pecas/screens/estoque_pecas_screen.dart';
import '../../features/estoque_pecas/screens/nova_peca_screen.dart';
import '../../features/estoque_pecas/screens/peca_detalhe_screen.dart';
import '../../features/crm_comercial/screens/crm_clientes_screen.dart';
import '../../features/crm_comercial/screens/novo_cliente_crm_screen.dart';
import '../../features/crm_comercial/screens/cliente_crm_detalhe_screen.dart';
import '../../features/crm_comercial/screens/editar_cliente_crm_screen.dart';
import '../../features/tco/screens/tco_screen.dart';
import '../../features/tco/screens/tco_detalhe_screen.dart';
import '../../features/patrimonio/screens/patrimonio_screen.dart';
import '../../features/patrimonio/screens/patrimonio_detalhe_screen.dart';
import '../../features/indicadores_frota/screens/indicadores_frota_screen.dart';
import '../../features/jornada_motoristas/screens/jornada_motoristas_screen.dart';
import '../../features/torre_de_controle/screens/torre_de_controle_screen.dart';
import '../../features/programacao_frota/screens/programacao_frota_screen.dart';
import '../../features/agendamentos_patio/screens/agendamentos_patio_screen.dart';
import '../../features/multas/screens/multas_screen.dart';
import '../../features/abastecimentos_negados/screens/abastecimentos_negados_screen.dart';
import '../../features/ajustes_pdv/ajustes_pdv_screen.dart';
import '../../features/multas/screens/nova_multa_screen.dart';
import '../../features/multas/screens/multa_detalhe_screen.dart';
import '../../features/checklist_veiculos/screens/checklist_veiculos_screen.dart';
import '../../features/checklist_veiculos/screens/checklist_veiculo_detalhe_screen.dart';
import '../../features/sinistros/screens/sinistros_screen.dart';
import '../../features/sinistros/screens/novo_sinistro_screen.dart';
import '../../features/oficinas/screens/oficinas_screen.dart';
import '../../features/precos_postos/screens/precos_postos_screen.dart';
import '../../features/rotograma/screens/rotograma_screen.dart';
import '../../features/rotograma/screens/rotograma_novo_screen.dart';
import '../../features/rotograma/screens/rotograma_editar_screen.dart';
import '../../features/rotograma/screens/rotograma_detalhe_screen.dart';
import '../../features/roteirizacao/screens/roteirizacao_screen.dart';
import '../../features/planos_viagem/screens/planos_viagem_screen.dart';
import '../../features/planos_viagem/screens/plano_viagem_novo_screen.dart';
import '../../features/planos_viagem/screens/plano_viagem_editar_screen.dart';
import '../../features/planos_viagem/providers/planos_viagem_provider.dart'
    show PrefillPlanoViagem;
import '../../features/negociacoes/screens/negociacoes_screen.dart';
import '../../features/negociacoes/screens/negociacao_detalhe_screen.dart';
import '../../features/negociacoes/screens/criar_negociacao_screen.dart';
import '../../features/parametros_uso/screens/parametros_uso_screen.dart';
import '../../features/parametros_uso/screens/vinculo_novo_screen.dart';
import '../../features/antifraude/screens/antifraude_screen.dart';
import '../../features/parametros_uso/screens/vinculo_editar_screen.dart';
import '../../features/parametros_nf/screens/parametros_nf_screen.dart';
import '../../features/pisos_antt/screens/pisos_antt_screen.dart';
import '../../features/notas_fiscais/screens/notas_fiscais_screen.dart';
import '../../features/notas_fiscais/screens/nota_fiscal_detalhe_screen.dart';
import '../../features/veiculos/screens/veiculos_screen.dart';
import '../../features/veiculos/screens/veiculo_novo_screen.dart';
import '../../features/veiculos/screens/veiculo_editar_screen.dart';
import '../../features/centros_custo/screens/centros_custo_screen.dart';
import '../../features/centros_custo/screens/centro_custo_novo_screen.dart';
import '../../features/centros_custo/screens/centro_custo_editar_screen.dart';
import '../../features/postos/screens/postos_screen.dart';
import '../../features/postos/screens/postos_buscar_screen.dart';
import '../../features/postos/screens/posto_detalhe_screen.dart';
import '../../features/abastecimentos/screens/abastecimentos_screen.dart';
import '../../features/abastecimentos/screens/abastecimento_novo_screen.dart';
import '../../features/abastecimentos/screens/abastecimento_detalhe_cliente_screen.dart';
import '../../features/abastecimentos/screens/abastecimentos_pendentes_aprovacao_screen.dart';
import '../../features/postos_internos/screens/postos_internos_screen.dart';
import '../../features/conferencia_precos/screens/conferencia_precos_screen.dart';
import '../../features/pneus/screens/pneus_screen.dart';
import '../../features/pneus/screens/pneu_form_screen.dart';
import '../../features/apolices_seguro/screens/apolices_seguro_screen.dart';
import '../../features/apolices_seguro/screens/apolice_form_screen.dart';
import '../../features/fidelidade_motoristas/screens/fidelidade_motoristas_screen.dart';
import '../../features/conciliacao_bancaria/screens/conciliacao_bancaria_screen.dart';
import '../../features/apuracao_tributaria/screens/apuracao_tributaria_screen.dart';
import '../../features/cotacoes/screens/cotacoes_screen.dart';
import '../../features/cotacoes/screens/cotacao_novo_screen.dart';
import '../../features/tabelas_frete/screens/tabelas_frete_screen.dart';
import '../../features/tabelas_frete/screens/tabela_frete_form_screen.dart';
import '../../features/faturas_fretes/screens/faturas_fretes_screen.dart';
import '../../features/faturas_fretes/screens/gerar_fatura_frete_screen.dart';
import '../../features/bolsa_fretes/screens/bolsa_fretes_screen.dart';
import '../../features/fiscal/screens/fiscal_screen.dart';
import '../../features/insights_ia/screens/insights_ia_screen.dart';
import '../../features/rebate_saving/screens/rebate_saving_screen.dart';
import '../../features/central_regras/screens/central_regras_screen.dart';
import '../../features/central_regras/screens/configuracoes_regras_screen.dart';
import '../../features/aprovacoes/screens/aprovacoes_screen.dart';
import '../../features/central_avisos/screens/meus_avisos_screen.dart';
import '../../features/central_avisos/screens/aviso_empresa_form_screen.dart';
import '../../features/treinamento/screens/treinamento_screen.dart';
import '../../features/posto/screens/chamados_posto_screen.dart';
import '../../features/posto/screens/chamado_novo_screen.dart';
import '../../features/posto/screens/chamado_detalhe_screen.dart';
import '../../features/chamados/screens/chamados_cliente_screen.dart';
import '../../features/chamados/screens/chamado_novo_cliente_screen.dart';
import '../../features/avisos/screens/avisos_screen.dart';
import '../../features/clientes/screens/clientes_screen.dart';
import '../../features/grupo_economico/screens/grupo_economico_screen.dart';
import '../../features/parcerias_locais/screens/parcerias_locais_screen.dart';
import '../../features/parcerias_locais/screens/item_parceria_novo_screen.dart';
import '../../features/parcerias_locais/screens/item_parceria_editar_screen.dart';
import '../../features/fretes/screens/fretes_screen.dart';
import '../../features/fretes/screens/frete_novo_screen.dart';
import '../../features/fretes/screens/frete_detalhe_screen.dart';
import '../../features/fretes/screens/motoristas_parceiros_screen.dart';
import '../services/auth_service.dart';
import '../services/sessao_provider.dart';
import '../services/permissoes_acesso.dart';

// Fase FLT-1 — pedido do Daniel: "dependendo de quem acessa o PWA será
// direcionado para o seu perfil". O redirect agora tem 3 camadas, na mesma
// ordem da web (ver src/app/(dashboard)/layout.tsx):
//   1. Sessão (logado ou não) — igual já existia.
//   2. MFA obrigatório (novo — mesmo gate do layout.tsx da web).
//   3. Perfil — "posto" vai pro shell próprio (/posto/...); qualquer outro
//      perfil logado (cliente ou admin) continua no shell genérico (/...).
//      A separação de admin/cliente DENTRO desse shell genérico (hoje
//      qualquer perfil "não-posto" vê o mesmo menu) segue fora de escopo
//      por ora — decisão do Daniel ao iniciar a Fase FLT-3, mesmo espírito
//      da decisão original aqui: só garantir que quem é posto NUNCA cai
//      nas telas de frota/cliente e vice-versa.
final appRouterProvider = Provider<GoRouter>((ref) => GoRouter(
      initialLocation: '/',
      redirect: (context, state) async {
        final loc = state.matchedLocation;
        final loggedIn = AuthService().isLoggedIn;

        if (!loggedIn) {
          return loc == '/login' ? null : '/login';
        }
        if (loc == '/login') return '/';

        // Camada 2 — MFA.
        final precisaMfa =
            await AuthService().precisaConfigurarOuVerificarMfa();
        if (precisaMfa) {
          return loc == '/mfa-pendente' ? null : '/mfa-pendente';
        }
        if (loc == '/mfa-pendente') return '/';

        // Camada 3 — empresa atual (achado real: Rede de Postos/grupo
        // econômico com 2+ empresas vinculadas não pode escolher sozinho
        // qual é "a atual" — ver comentário em sessao_provider.dart).
        final sessao = await ref.read(sessaoProvider.future);
        if (sessao.precisaEscolherEmpresa) {
          return loc == '/selecionar-empresa' ? null : '/selecionar-empresa';
        }
        // Pedido do Daniel — seletor de "trocar empresa" acessível a
        // qualquer momento (não só no gate inicial), pra quem tem 2+
        // postos na Rede de Postos poder alternar entre eles. Só bloqueia
        // acesso voluntário à tela quando não há nada pra escolher (conta
        // de 1 empresa só) — nesse caso não faz sentido a tela existir.
        // O `return null` (em vez de só deixar cair pra Camada 4) é
        // necessário: sem ele, a Camada 4 abaixo redireciona o posto de
        // volta pra /posto por essa rota não começar com "/posto".
        if (loc == '/selecionar-empresa') {
          return sessao.empresasIds.length <= 1 ? '/' : null;
        }

        // Camada 4 — perfil (posto x demais).
        // Hotfix (achado real: "Ver histórico" de uma cobrança levava pro
        // Dashboard): `loc.startsWith('/posto')` também batia em
        // '/postos-cobranca/...' e '/postos' (Postos Revendedores, rota do
        // CLIENTE) — "posto" é prefixo de string dessas duas. Trocado por
        // comparação exata ou com barra, que só bate nas rotas de verdade
        // do shell /posto/... .
        final estaEmRotaPosto = loc == '/posto' || loc.startsWith('/posto/');
        if (sessao.ehPosto && !estaEmRotaPosto) return '/posto';
        if (!sessao.ehPosto && estaEmRotaPosto) return '/';

        // Camada 5 — permissões (Fase enforcement-permissoes, 04/08/2026,
        // pedido do Daniel: "as permissoes deveriam travar se estiverem
        // desligadas, tanto na web quanto no PWA"). Mesma lógica da web
        // ((dashboard)/layout.tsx + src/lib/permissoes.ts): admin e o
        // e-mail do Daniel nunca são bloqueados; uma rota sem "aba_"
        // mapeada (ou sem linha na matriz) fica liberada por padrão
        // (fail-open); o destino do redirect (`/` ou `/posto`) está em
        // `rotasNuncaBloqueadas`, então não tem como entrar em loop.
        if (!ehBypassPermissao(sessao.perfil, sessao.email)) {
          final mapa =
              await ref.read(permissoesMapaProvider(sessao.perfil).future);
          if (!temAcesso(mapa, resolverFuncionalidadeDaRota(loc))) {
            return sessao.ehPosto ? '/posto' : '/';
          }
        }

        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(
            path: '/mfa-pendente',
            builder: (_, __) => const MfaPendenteScreen()),
        GoRoute(
            path: '/selecionar-empresa',
            builder: (_, __) => const SelecionarEmpresaScreen()),

        // Fase FLT-3 — shell da visão Cliente, reescrito do zero (ver
        // comentário completo em home_screen.dart: as 18 telas antigas
        // usavam um backend Python legado com auth quebrada). "/" e
        // "/dashboard" apontam pro mesmo Dashboard real (a web não tem uma
        // landing separada tipo "Comece seu dia" pra cliente — cai direto
        // no /dashboard). Todo o resto é placeholder até virar tela de
        // verdade, uma de cada vez (ver lista de tarefas FLT-3).
        ShellRoute(
          builder: (c, s, child) => HomeScreen(child: child),
          routes: [
            GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
            GoRoute(
                path: '/dashboard',
                builder: (_, __) => const DashboardScreen()),
            // Drill down do painel 10 (Preço pago vs. ANP) — espelha /dashboard/preco-anp da web.
            GoRoute(
              path: '/dashboard/preco-anp',
              builder: (_, state) {
                final agora = DateTime.now();
                return PrecoAnpDetalheScreen(
                  ano: int.tryParse(state.uri.queryParameters['ano'] ?? '') ??
                      agora.year,
                  mes: int.tryParse(state.uri.queryParameters['mes'] ?? '') ??
                      agora.month,
                  categoria: state.uri.queryParameters['cat'],
                );
              },
            ),
            GoRoute(
                path: '/assistente',
                builder: (_, __) => const AssistenteClienteScreen()),
            GoRoute(
                path: '/assinatura',
                builder: (_, __) => const AssinaturaClienteScreen()),
            GoRoute(
                path: '/avaliar', builder: (_, __) => const AvaliacaoScreen()),
            GoRoute(
                path: '/financeiro',
                builder: (_, __) => const FinanceiroScreen()),
            GoRoute(
              path: '/faturas/:id',
              builder: (_, state) =>
                  FaturaDetalheScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: '/ciclos-abertos/:negociacaoId',
              builder: (_, state) => CicloAbertoClienteDetalheScreen(
                  negociacaoId: state.pathParameters['negociacaoId']!),
            ),
            // Sem :id na URL de propósito — os dados já estão carregados na
            // tela de Financeiro (ver comentário em
            // posto_cobranca_detalhe_screen.dart), passados via `extra` do
            // GoRouter em vez de uma consulta nova ao banco.
            GoRoute(
              path: '/postos-cobranca/detalhe',
              builder: (_, state) => state.extra as PostoCobrancaDetalheScreen,
            ),
            // Fase FLT-3 — Documentos (cliente): porta 1:1 direta, sem tela
            // nova. O próprio documentos_provider.dart já documenta que é
            // "mesma tela pra posto e cliente na web" (nenhum campo/fluxo
            // bifurca por segmento — lê sessao.empresaId e pronto).
            GoRoute(
                path: '/documentos',
                builder: (_, __) => const DocumentosScreen()),
            GoRoute(
                path: '/inteligencia-rede',
                builder: (_, __) => const InteligenciaRedeScreen()),
            // Fase FLT-3 — Privacidade (LGPD) cliente: porta 1:1 direta,
            // mesmo espírito de Documentos. O próprio lgpd_provider.dart já
            // documenta que na web é uma ÚNICA rota /lgpd compartilhada por
            // cliente/posto (conteúdo idêntico, só muda onde o link aparece
            // no menu) — e o provider só lê `sessao.email`/`empresasIds`,
            // sem bifurcação por segmento.
            GoRoute(path: '/lgpd', builder: (_, __) => const LgpdScreen()),
            // Fase FLT-3 — Chamados (cliente): telas próprias (rotas sem
            // prefixo /posto), mas providers/service 100% compartilhados
            // com a FLT-2 (ver comentário em chamados_cliente_screen.dart).
            // ChamadoDetalheScreen é reaproveitada DIRETO — não tem rota
            // hardcoded nenhuma dentro dela.
            GoRoute(
                path: '/chamados',
                builder: (_, __) => const ChamadosClienteScreen()),
            GoRoute(
                path: '/chamados/novo',
                builder: (_, __) => const ChamadoNovoClienteScreen()),
            GoRoute(
                path: '/chamados/:id',
                builder: (_, state) =>
                    ChamadoDetalheScreen(id: state.pathParameters['id']!)),
            // Fase Central-Avisos (28/07/2026) — mesma tela AvisosScreen
            // reaproveitada pelos dois shells (cliente aqui, posto abaixo em
            // /posto/avisos) — provider já lê `sessao` sozinho, sem
            // bifurcação de segmento.
            GoRoute(path: '/avisos', builder: (_, __) => const AvisosScreen()),
            GoRoute(
                path: '/clientes', builder: (_, __) => const ClientesScreen()),
            GoRoute(
                path: '/grupo-economico',
                builder: (_, __) => const GrupoEconomicoScreen()),
            // Fase FLT-3 — Usuários (cliente): telas próprias (mesmo
            // espírito de Chamados), providers/service compartilhados com
            // a FLT-2. UsuarioEditarScreen reaproveitada DIRETO — não tem
            // rota hardcoded dentro dela.
            GoRoute(
                path: '/usuarios',
                builder: (_, __) => const UsuariosClienteScreen()),
            GoRoute(
                path: '/usuarios/novo',
                builder: (_, __) => const UsuarioNovoClienteScreen()),
            GoRoute(
              path: '/usuarios/:email',
              builder: (_, state) => UsuarioEditarScreen(
                  email: Uri.decodeComponent(state.pathParameters['email']!)),
            ),
            GoRoute(
                path: '/motoristas',
                builder: (_, __) => const MotoristasScreen()),
            GoRoute(
                path: '/motoristas/novo',
                builder: (_, __) => const MotoristaNovoScreen()),
            GoRoute(
              path: '/motoristas/:id',
              builder: (_, state) =>
                  MotoristaEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/veiculos', builder: (_, __) => const VeiculosScreen()),
            GoRoute(
                path: '/veiculos/novo',
                builder: (_, __) => const VeiculoNovoScreen()),
            GoRoute(
              path: '/veiculos/:id',
              builder: (_, state) =>
                  VeiculoEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/centros-custo',
                builder: (_, __) => const CentrosCustoScreen()),
            GoRoute(
                path: '/centros-custo/novo',
                builder: (_, __) => const CentroCustoNovoScreen()),
            GoRoute(
              path: '/centros-custo/:id',
              builder: (_, state) =>
                  CentroCustoEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(path: '/postos', builder: (_, __) => const PostosScreen()),
            GoRoute(
                path: '/postos-internos',
                builder: (_, __) => const PostosInternosScreen()),
            GoRoute(
                path: '/conferencia-precos',
                builder: (_, __) => const ConferenciaPrecosScreen()),
            GoRoute(path: '/pneus', builder: (_, __) => const PneusScreen()),
            GoRoute(
                path: '/pneus/novo',
                builder: (_, __) => const PneuFormScreen()),
            GoRoute(
              path: '/pneus/:id/editar',
              builder: (_, state) =>
                  PneuFormScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/apolices-seguro',
                builder: (_, __) => const ApolicesSeguroScreen()),
            GoRoute(
                path: '/apolices-seguro/nova',
                builder: (_, __) => const ApoliceFormScreen()),
            GoRoute(
              path: '/apolices-seguro/:id/editar',
              builder: (_, state) =>
                  ApoliceFormScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/fidelidade-motoristas',
                builder: (_, __) => const FidelidadeMotoristasScreen()),
            GoRoute(
                path: '/conciliacao-bancaria',
                builder: (_, __) => const ConciliacaoBancariaScreen()),
            GoRoute(
                path: '/apuracao-tributaria',
                builder: (_, __) => const ApuracaoTributariaScreen()),
            GoRoute(
                path: '/cotacoes', builder: (_, __) => const CotacoesScreen()),
            GoRoute(
                path: '/cotacoes/novo',
                builder: (_, __) => const CotacaoNovoScreen()),
            GoRoute(
                path: '/tabelas-frete',
                builder: (_, __) => const TabelasFreteScreen()),
            GoRoute(
                path: '/tabelas-frete/novo',
                builder: (_, __) => const TabelaFreteFormScreen()),
            GoRoute(
              path: '/tabelas-frete/:id/editar',
              builder: (_, state) =>
                  TabelaFreteFormScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/faturas-fretes',
                builder: (_, __) => const FaturasFretesScreen()),
            GoRoute(
                path: '/faturas-fretes/gerar',
                builder: (_, __) => const GerarFaturaFreteScreen()),
            GoRoute(
                path: '/bolsa-fretes',
                builder: (_, __) => const BolsaFretesScreen()),
            GoRoute(path: '/fiscal', builder: (_, __) => const FiscalScreen()),
            GoRoute(
                path: '/insights-ia',
                builder: (_, __) => const InsightsIaScreen()),
            // Etapa 2D (06/12/2026) — porta de /rebate da web (termômetro de
            // rebate e Saving na veia). Só gestor da frota e admin: a tela
            // confere o perfil e o banco aplica pode_ver_rebate.
            GoRoute(
                path: '/rebate',
                builder: (_, __) => const RebateSavingScreen()),
            GoRoute(
                path: '/postos/buscar',
                builder: (_, __) => const PostosBuscarScreen()),
            GoRoute(
              path: '/postos/:cnpj',
              builder: (_, state) =>
                  PostoDetalheScreen(cnpj: state.pathParameters['cnpj']!),
            ),
            GoRoute(
                path: '/abastecimentos',
                builder: (_, __) => const AbastecimentosScreen()),
            GoRoute(
                path: '/abastecimentos/novo',
                builder: (_, __) => const AbastecimentoNovoScreen()),
            GoRoute(
                path: '/abastecimentos/aprovacao',
                builder: (_, __) =>
                    const AbastecimentosPendentesAprovacaoScreen()),
            GoRoute(
              path: '/abastecimentos/:chave',
              builder: (_, state) => AbastecimentoDetalheClienteScreen(
                  chave: state.pathParameters['chave']!),
            ),
            GoRoute(
                path: '/notas-fiscais',
                builder: (_, __) => const NotasFiscaisScreen()),
            GoRoute(
              path: '/notas-fiscais/:notaId',
              builder: (_, state) => NotaFiscalDetalheScreen(
                  notaId: state.pathParameters['notaId']!),
            ),
            // Pedido do Daniel: "Retirar a aba de Anomalias" — mesma decisão
            // já tomada na web (Ações Sugeridas cobre tudo que Anomalias
            // detectava). Rota mantida só como redirect pra não quebrar
            // favoritos/links antigos, mesmo padrão do web
            // (acoes-sugeridas/actions.ts).
            GoRoute(
                path: '/anomalias', redirect: (_, __) => '/acoes-sugeridas'),
            GoRoute(
                path: '/acoes-sugeridas',
                builder: (_, __) => const AcoesSugeridasScreen()),
            GoRoute(
                path: '/central-regras',
                builder: (_, __) => const CentralRegrasScreen()),
            GoRoute(
                path: '/central-regras/configuracoes',
                builder: (_, __) => const ConfiguracoesRegrasScreen()),
            GoRoute(
                path: '/aprovacoes',
                builder: (_, __) => const AprovacoesScreen()),
            GoRoute(
                path: '/central-avisos/gerenciar',
                builder: (_, __) => const MeusAvisosScreen()),
            GoRoute(
                path: '/central-avisos/gerenciar/novo',
                builder: (_, __) => const AvisoEmpresaFormScreen()),
            GoRoute(
              path: '/central-avisos/gerenciar/:id/editar',
              builder: (_, state) => AvisoEmpresaFormScreen(
                  id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/treinamento',
                builder: (_, __) => const TreinamentoScreen()),
            GoRoute(
                path: '/combustivel-ideal',
                builder: (_, __) => const CombustivelIdealScreen()),
            GoRoute(
                path: '/pegada-carbono',
                builder: (_, __) => const PegadaCarbonoScreen()),
            GoRoute(
                path: '/roteirizacao',
                builder: (_, __) => const RoteirizacaoScreen()),
            GoRoute(
                path: '/rotograma',
                builder: (_, __) => const RotogramaScreen()),
            GoRoute(
                path: '/rotograma/novo',
                builder: (_, __) => const RotogramaNovoScreen()),
            GoRoute(
              path: '/rotograma/:id/editar',
              builder: (_, state) =>
                  RotogramaEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: '/rotograma/:id',
              builder: (_, state) =>
                  RotogramaDetalheScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/parcerias-locais',
                builder: (_, __) => const ParceriasLocaisScreen()),
            GoRoute(
                path: '/parcerias-locais/novo',
                builder: (_, __) => const ItemParceriaNovoScreen()),
            GoRoute(
              path: '/parcerias-locais/:id/editar',
              builder: (_, state) =>
                  ItemParceriaEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/planos-viagem',
                builder: (_, __) => const PlanosViagemScreen()),
            // Fase Pré-Pedido (28/07/2026) — `extra` opcional (PrefillPlanoViagem)
            // vindo do botão "Criar Plano de Viagem" na Roteirização.
            GoRoute(
              path: '/planos-viagem/novo',
              builder: (_, state) => PlanoViagemNovoScreen(
                  prefill: state.extra as PrefillPlanoViagem?),
            ),
            GoRoute(
              path: '/planos-viagem/:id/editar',
              builder: (_, state) =>
                  PlanoViagemEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/negociacoes',
                builder: (_, __) => const NegociacoesClienteScreen()),
            GoRoute(
                path: '/negociacoes/novo',
                builder: (_, __) => const CriarNegociacaoClienteScreen()),
            GoRoute(
              path: '/negociacoes/:id',
              builder: (_, state) => NegociacaoDetalheClienteScreen(
                  id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/precos-postos',
                builder: (_, __) => const PrecosPostosScreen()),
            GoRoute(
                path: '/manutencao-preditiva',
                builder: (_, __) => const ManutencaoPreditivaScreen()),
            GoRoute(
              path: '/manutencao-preditiva/:placa',
              builder: (_, state) => ManutencaoPreditivaDetalheScreen(
                  placa: state.pathParameters['placa']!),
            ),
            // Fase Grupo 1 Rodopar item 2 (03/08/2026, benchmark FNI vs
            // Rodopar/Datapar) — Estoque de Peças na Manutenção.
            GoRoute(
                path: '/estoque-pecas',
                builder: (_, __) => const EstoquePecasScreen()),
            GoRoute(
                path: '/estoque-pecas/nova',
                builder: (_, __) => const NovaPecaScreen()),
            GoRoute(
                path: '/estoque-pecas/:id',
                builder: (_, state) =>
                    PecaDetalheScreen(id: state.pathParameters['id']!)),
            // Fase Grupo 2 (Rodopar/Datapar, item 5, 03/08/2026) — CRM
            // Comercial: carteira de clientes-tomadores + funil de propostas
            // (lê cotacoes) + histórico de relacionamento.
            GoRoute(
                path: '/crm-comercial',
                builder: (_, __) => const CrmClientesScreen()),
            GoRoute(
                path: '/crm-comercial/novo',
                builder: (_, __) => const NovoClienteCrmScreen()),
            GoRoute(
                path: '/crm-comercial/:id',
                builder: (_, state) =>
                    ClienteCrmDetalheScreen(id: state.pathParameters['id']!)),
            GoRoute(
                path: '/crm-comercial/:id/editar',
                builder: (_, state) => EditarClienteCrmScreen(
                    clienteId: state.pathParameters['id']!)),
            // Fase TCO (29/07/2026) — Custo Total de Propriedade por veículo.
            GoRoute(path: '/tco', builder: (_, __) => const TcoScreen()),
            GoRoute(
              path: '/tco/:placa',
              builder: (_, state) =>
                  TcoDetalheScreen(placa: state.pathParameters['placa']!),
            ),
            // Fase Grupo 2 (Rodopar, item 6, 03/08/2026) — Patrimônio formal
            // (depreciação contábil linha reta + correções do ativo).
            GoRoute(
                path: '/patrimonio',
                builder: (_, __) => const PatrimonioScreen()),
            GoRoute(
              path: '/patrimonio/:placa',
              builder: (_, state) => PatrimonioDetalheScreen(
                  placa: state.pathParameters['placa']!),
            ),
            // Fase Indicadores-da-Frota (30/07/2026).
            GoRoute(
                path: '/indicadores-frota',
                builder: (_, __) => const IndicadoresFrotaScreen()),
            // Fase Painel-Jornada-Motorista (17/08/2026, pedido do Daniel:
            // painel do gestor com indicadores de jornada, "Web e PWA juntos
            // desde já").
            GoRoute(
                path: '/jornada-motoristas',
                builder: (_, __) => const JornadaMotoristasScreen()),
            // Fase Onda-2 (benchmark TicketLog, item #4) — Gestão de Multas.
            GoRoute(path: '/multas', builder: (_, __) => const MultasScreen()),
            GoRoute(
                path: '/abastecimentos-negados',
                builder: (_, __) => const AbastecimentosNegadosScreen()),
            GoRoute(
                path: '/ajustes-pdv',
                builder: (_, __) => const AjustesPdvScreen()),
            GoRoute(
                path: '/multas/nova',
                builder: (_, __) => const NovaMultaScreen()),
            GoRoute(
                path: '/multas/:id',
                builder: (_, state) =>
                    MultaDetalheScreen(id: state.pathParameters['id']!)),
            // Fase Indicadores-da-Frota C (30/07/2026) — checklist de inspeção
            // veicular e sinistros/acidentes, os 2 fluxos de captura que
            // faltavam pros 8 KPIs do benchmark.
            GoRoute(
                path: '/checklist-veiculos',
                builder: (_, __) => const ChecklistVeiculosScreen()),
            GoRoute(
              path: '/checklist-veiculos/:placa',
              builder: (_, state) => ChecklistVeiculoDetalheScreen(
                  placa: state.pathParameters['placa']!),
            ),
            GoRoute(
                path: '/sinistros',
                builder: (_, __) => const SinistrosScreen()),
            GoRoute(
                path: '/sinistros/novo',
                builder: (_, __) => const NovoSinistroScreen()),
            // Fase Onda-2 (benchmark TicketLog, item #5) — Rede de Oficinas
            // Credenciadas com Orçamento (catálogo + minhas solicitações).
            // CRUD do catálogo nacional continua exclusivo da web
            // (/administracao/oficinas-credenciadas) — mesma decisão já
            // tomada pra Central de Avisos (avisos/avisos_screen.dart é só
            // leitura no PWA, o CRUD é admin-web-only).
            GoRoute(
                path: '/oficinas', builder: (_, __) => const OficinasScreen()),
            GoRoute(
                path: '/parametros-uso',
                builder: (_, __) => const ParametrosUsoScreen()),
            GoRoute(
                path: '/antifraude',
                builder: (_, __) => const AntifraudeScreen()),
            GoRoute(
                path: '/parametros-uso/novo',
                builder: (_, __) => const VinculoNovoScreen()),
            GoRoute(
              path: '/parametros-uso/:id/editar',
              builder: (_, state) =>
                  VinculoEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/parametros-nf',
                builder: (_, __) => const ParametrosNFScreen()),
            GoRoute(
                path: '/pisos-antt',
                builder: (_, __) => const PisosAnttScreen()),
            GoRoute(
                path: '/relatorios',
                builder: (_, __) => const RelatoriosScreen()),
            // "Integrações" (era EmConstrucaoScreen) foi removida do menu e
            // do router por decisão do Daniel — não faz sentido gerenciar
            // conexões de integração (PróFrotas, planilhas etc.) num PWA de
            // celular; segue existindo só na web.
            GoRoute(
                path: '/permissoes',
                builder: (_, __) => const PermissoesScreen()),
            GoRoute(
                path: '/configuracoes',
                builder: (_, __) => const ConfiguracoesSistemaScreen()),
            GoRoute(
                path: '/avaliacoes',
                builder: (_, __) => const AvaliacoesAdminScreen()),
            GoRoute(
                path: '/assinaturas',
                builder: (_, __) => const AssinaturasAdminScreen()),
            GoRoute(
                path: '/documentos-empresas',
                builder: (_, __) => const DocumentosEmpresasListaScreen()),
            GoRoute(
              path: '/documentos-empresas/:id',
              builder: (_, state) => DocumentosEmpresaDetalheScreen(
                  empresaId: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/redes-postos',
                builder: (_, __) => const RedesPostosAdminListaScreen()),
            GoRoute(
                path: '/redes-postos/nova',
                builder: (_, __) => const NovaRedeAdminScreen()),
            GoRoute(
              path: '/redes-postos/:id',
              builder: (_, state) => RedePostoAdminDetalheScreen(
                  redeId: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/postos-duplicados',
                builder: (_, __) => const PostosDuplicadosScreen()),
            GoRoute(
                path: '/grupos-economicos',
                builder: (_, __) => const GruposEconomicosAdminListaScreen()),
            GoRoute(
                path: '/grupos-economicos/novo',
                builder: (_, __) => const NovoGrupoEconomicoAdminScreen()),
            GoRoute(
              path: '/grupos-economicos/:id',
              builder: (_, state) => GrupoEconomicoAdminDetalheScreen(
                  grupoId: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/clientes-admin',
                builder: (_, __) => const ClientesAdminListaScreen()),
            // Fase PWA-Fretes — só visão CLIENTE (o motorista tem seu
            // próprio app, estrada-que-cuida). Mesmas RPCs SECURITY DEFINER
            // já usadas pela web (negociação, avaliação, parceiros).
            GoRoute(path: '/fretes', builder: (_, __) => const FretesScreen()),
            GoRoute(
                path: '/fretes/novo',
                builder: (_, __) => const FreteNovoScreen()),
            GoRoute(
              path: '/fretes/:id',
              builder: (_, state) =>
                  FreteDetalheScreen(freteId: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/motoristas-parceiros',
                builder: (_, __) => const MotoristasParceirosScreen()),
            // Fase Torre-de-Controle-Leve + Programacao-Frota (03/08/2026,
            // benchmark FNI vs KMM/Rodopar) — porta das telas web equivalentes.
            GoRoute(
                path: '/torre-de-controle',
                builder: (_, __) => const TorreDeControleScreen()),
            GoRoute(
                path: '/programacao',
                builder: (_, __) => const ProgramacaoFrotaScreen()),
            // Fase agendamento-patio (04/08/2026, benchmark FNI vs KMM,
            // Grupo 2 item 8) — porta de agendamentos-patio/page.tsx (web).
            GoRoute(
                path: '/agendamentos-patio',
                builder: (_, __) => const AgendamentosPatioScreen()),
          ],
        ),

        // Fase FLT-1 — shell da visão Posto (novo). Telas ainda placeholder
        // (EmConstrucaoScreen) — cada uma vira uma tela de verdade na Fase
        // FLT-2, uma por vez (ver lista de tarefas). Fase FLT-2: /posto
        // (Dashboard) já é real — ver posto_dashboard_screen.dart.
        ShellRoute(
          builder: (c, s, child) => PostoHomeScreen(child: child),
          routes: [
            GoRoute(
                path: '/posto',
                builder: (_, __) => const PostoDashboardScreen()),
            GoRoute(
                path: '/posto/meu-posto',
                builder: (_, __) => const MeuPostoScreen()),
            GoRoute(
                path: '/posto/rede-postos',
                builder: (_, __) => const RedePostosScreen()),
            GoRoute(
                path: '/posto/rede-postos/nova',
                builder: (_, __) => const NovaRedeScreen()),
            GoRoute(
                path: '/posto/assistente',
                builder: (_, __) => const AssistentePostoScreen()),
            GoRoute(
                path: '/posto/assinatura',
                builder: (_, __) => const AssinaturaScreen()),
            GoRoute(
                path: '/posto/avaliar',
                builder: (_, __) => const AvaliarScreen()),
            GoRoute(
                path: '/posto/financeiro',
                builder: (_, __) => const FinanceiroPostoScreen()),
            GoRoute(
                path: '/posto/lgpd', builder: (_, __) => const LgpdScreen()),
            GoRoute(
                path: '/posto/meus-dados',
                builder: (_, __) => const MeusDadosScreen()),
            GoRoute(
                path: '/posto/documentos',
                builder: (_, __) => const DocumentosScreen()),
            GoRoute(
                path: '/posto/usuarios',
                builder: (_, __) => const UsuariosScreen()),
            GoRoute(
                path: '/posto/usuarios/novo',
                builder: (_, __) => const UsuarioNovoScreen()),
            GoRoute(
              path: '/posto/usuarios/:email',
              builder: (_, state) => UsuarioEditarScreen(
                  email: Uri.decodeComponent(state.pathParameters['email']!)),
            ),
            GoRoute(
                path: '/posto/parcerias-locais',
                builder: (_, __) => const ParceriasLocaisScreen()),
            GoRoute(
                path: '/posto/parcerias-locais/novo',
                builder: (_, __) => const ItemParceriaNovoScreen()),
            GoRoute(
              path: '/posto/parcerias-locais/:id/editar',
              builder: (_, state) =>
                  ItemParceriaEditarScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/posto/negociacoes',
                builder: (_, __) => const NegociacoesScreen()),
            GoRoute(
                path: '/posto/negociacoes/novo',
                builder: (_, __) => const CriarNegociacaoScreen()),
            GoRoute(
              path: '/posto/negociacoes/:id',
              builder: (_, state) =>
                  NegociacaoDetalheScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
                path: '/posto/abastecimentos',
                builder: (_, __) => const AbastecimentosPostoScreen()),
            GoRoute(
              path: '/posto/abastecimentos/:chave',
              builder: (_, state) => AbastecimentoDetalheScreen(
                  chave: state.pathParameters['chave']!),
            ),
            GoRoute(
                path: '/posto/clientes',
                builder: (_, __) => const ClientesPostoScreen()),
            GoRoute(
              path: '/posto/clientes/:id',
              builder: (_, state) =>
                  ClientePostoDetalheScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: '/posto/faturas/:id',
              builder: (_, state) =>
                  FaturaPostoDetalheScreen(id: state.pathParameters['id']!),
            ),
            GoRoute(
              path: '/posto/ciclos-abertos/:negociacaoId',
              builder: (_, state) => CicloAbertoDetalheScreen(
                  negociacaoId: state.pathParameters['negociacaoId']!),
            ),
            GoRoute(
                path: '/posto/precos',
                builder: (_, __) => const PrecosPostoScreen()),
            GoRoute(
                path: '/posto/chamados',
                builder: (_, __) => const ChamadosPostoScreen()),
            GoRoute(
                path: '/posto/chamados/novo',
                builder: (_, __) => const ChamadoNovoScreen()),
            GoRoute(
              path: '/posto/chamados/:id',
              builder: (_, state) =>
                  ChamadoDetalheScreen(id: state.pathParameters['id']!),
            ),
            // Fase Central-Avisos (28/07/2026) — mesma AvisosScreen do shell
            // cliente (ver /avisos acima), só com path prefixado /posto.
            GoRoute(
                path: '/posto/avisos',
                builder: (_, __) => const AvisosScreen()),
            // Fase Pré-Pedido (28/07/2026) — porta de /pre-pedidos (web),
            // consulta pro posto conferir antes de liberar abastecimento.
            GoRoute(
                path: '/posto/pre-pedidos',
                builder: (_, __) => const PrePedidosPostoScreen()),
          ],
        ),
      ],
    ));
