# AdoTHE — Mapeamento de Abrigos e Adoção de Animais em Teresina (PI)

Aplicativo móvel multiplataforma desenvolvido em **Flutter** para a disciplina de **Programação para Dispositivos Móveis (IFPI — Prof. Otilio Paulo)**. O **AdoTHE** mapeia abrigos e ONGs de proteção animal em **Teresina - PI**, permitindo localizar abrigos via **Google Maps API**, buscar endereços, traçar rotas, consultar animais disponíveis para adoção com fotos reais, verificar necessidades de doação e agendar visitas, adoções ou entregas de doações sincronizadas em tempo real no **Firebase Cloud Firestore**.

---

## 1. Funcionalidades Principais

- **Autenticação Completa (`Firebase Authentication`)**:
  - Login com e-mail e senha (`signInWithEmailAndPassword`);
  - Cadastro de novos usuários (`createUserWithEmailAndPassword`);
  - Recuperação de senha por e-mail (`sendPasswordResetEmail`);
  - Autenticação rápida com conta **Google** (`signInWithGoogleAccount`);
  - **Modo Visitante** (acesso somente leitura para explorar abrigos e animais, com bloqueio de segurança nas ações de agendamento);
  - Renovação automática de token JWT (`refreshToken`) e proteção de rotas.
- **Mapeamento e Rotas (`Google Maps API`)**:
  - Exibição georreferenciada dos abrigos em Teresina com estilo minimalista (*Clean UX* sem poluição de POIs comerciais);
  - Busca de endereços, bairros e abrigos integrada à **Google Maps Geocoding API**;
  - Filtro combinado por **regiões de Teresina** (*Zona Leste*, *Zona Sul*, *Zona Norte*, *Zona Sudeste*) e por **necessidade de doação**;
  - Cálculo de distância geodésica (Fórmula de Haversine), tempo estimado, traçado de rota (`Polyline`) no mapa e abertura direta no **Google Maps**.
- **Catálogo de Animais e Doações**:
  - Vitrine visual com fotos dos animais, busca livre (nome, espécie, raça, abrigo) e filtro por porte;
  - Ampliação de fotos com indicadores de saúde (*Vacinado*, *Castrado*, *Vermifugado*);
  - Listagem de itens prioritários de doação (ração, medicamentos, insumos) por abrigo.
- **Persistência em Nuvem (`Cloud Firestore`)**:
  - Sincronização das coleções `abrigos` e `agendamentos` no projeto Firebase `adothe-df95d`;
  - Isolamento por usuário autenticado (`userId` / `uid`), garantindo que cada conta visualize e gerencie exclusivamente seus próprios agendamentos.

---

## 2. Arquitetura do Projeto (MVC)

O código segue estritamente o padrão **MVC (Model-View-Controller)** organizado nas cinco camadas exigidas:

```text
lib/
├── models/         # Modelos de domínio e serialização (AbrigoAdocao, AnimalAdocao, SolicitacaoAdocao)
├── views/          # Interfaces Clean UX (LoginView, HomeMapaView, AnimaisAdocaoView, AbrigoDetalheView, etc.)
│   └── widgets/    # Componentes visuais reutilizáveis e acessíveis
├── controllers/    # Regras de negócio e gerenciamento de estado (AbrigoController, AuthController)
├── services/       # Integrações externas com Google Maps API e Cloud Firestore
├── utils/          # Utilitários geográficos (Haversine), validadores de formulário e abridores de URL
├── data/           # Base seed inicial dos abrigos e ONGs de Teresina - PI
├── firebase_options.dart
└── main.dart
```

### Diagrama de Classes MVC

```mermaid
classDiagram
    direction TB
    class AbrigoAdocao {
        +String id
        +String nome
        +String sigla
        +String zona
        +double latitude
        +double longitude
        +List~String~ necessidadesDoacao
        +List~AnimalAdocao~ animaisDisponiveis
    }
    class AnimalAdocao {
        +String id
        +String nome
        +String especie
        +String porte
        +bool vacinado
        +bool castrado
        +String? fotoAsset
    }
    class SolicitacaoAdocao {
        +String id
        +String userId
        +String abrigoId
        +String tipoAgendamento
        +String dataVisita
        +toMap() Map
    }
    class AuthController {
        +bool estaLogado
        +bool modoVisitante
        +bool podeAgendar
        +entrar(email, senha)
        +cadastrar(email, senha)
        +enviarRecuperacaoSenha(email)
        +entrarComGoogle(email)
        +entrarComoVisitante()
        +sair()
    }
    class AbrigoController {
        +List~AbrigoAdocao~ abrigosFiltrados
        +Set~Polyline~ polylinesRotaAtiva
        +buscarEnderecosNoMapa(consulta)
        +tracarRotaParaAbrigo(abrigo)
        +registrarSolicitacaoAdocao(...)
        +removerSolicitacao(id)
    }

    AbrigoAdocao "1" *-- "many" AnimalAdocao
    AbrigoController --> AbrigoAdocao
    AbrigoController --> SolicitacaoAdocao
    AbrigoController --> AuthController
```

---

## 3. Modelagem do Banco de Dados (Cloud Firestore)

```mermaid
erDiagram
    USUARIO_AUTH ||--o{ AGENDAMENTO : "realiza (1:N)"
    ABRIGO ||--o{ ANIMAL : "acolhe (1:N)"
    ABRIGO ||--o{ AGENDAMENTO : "recebe (1:N)"

    USUARIO_AUTH {
        string uid PK
        string email
        string displayName
        string provider
    }

    ABRIGO {
        string id PK
        string nome
        string sigla
        string zona
        string bairro
        string endereco
        string telefone
        double latitude
        double longitude
        boolean precisaDoacao
        array necessidadesDoacao
    }

    AGENDAMENTO {
        string id PK
        string userId FK
        string abrigoId FK
        string tipoAgendamento
        string animalNome
        string nomeAdotante
        string telefone
        string email
        string bairroMoradia
        string dataVisita
        string observacoes
        string criadoEm
    }

    ANIMAL {
        string id PK
        string abrigoId FK
        string nome
        string especie
        string raca
        string porte
        boolean vacinado
        boolean castrado
        boolean vermifugado
    }
```

---

## 4. Divisão de Responsabilidades da Equipe

| Integrante | GitHub | Responsabilidades no Projeto |
| :--- | :--- | :--- |
| **Francisco de Cássio da Silva Mourão Júnior** | `@Francisco-Cassio` | Configuração inicial do projeto e plataformas (Android/iOS/Web, `applicationId`, permissões e ícones `AdoTHE`), integração com **Google Maps API** (exibição georreferenciada, estilização Clean UX sem POIs, busca de endereços com Geocoding e traçado de rotas `Polyline`), `HomeMapaView` e gerência de branches/merges. |
| **Álvaro Miguel Rodrigues Aquino Costa** | `@alvaro-miguel` | Modelagem de dados (`abrigo_model.dart`, *seed* de Teresina e `lib/utils/`), integração com **Firebase Core, Authentication e Cloud Firestore** (`FirestoreService`, regras de segurança, renovação de token JWT e escopo por `userId`), `AuthController` e `LoginView` (Login, Cadastro, Recuperação de Senha, Login com Google e Modo Visitante). |
| **Isaac de Jesus Santos** | `@Isaacst07` | Implementação do `AbrigoController`, curadoria de fotos e componentes acessíveis (`assets/pets/`, `adocao_widgets.dart`), telas `AbrigoDetalheView`, `AnimaisAdocaoView`, `FormularioAdocaoView` e `AgendamentosView`, suíte de testes unitários e de integração (`test/`) e documentação técnica. |

---

## 5. Como Executar e Testar

### Pré-requisitos
- **Flutter SDK** (`>= 3.11`) e **Dart SDK** instalados.

### Configurar chaves de API (Segurança)
As chaves do **Firebase** e do **Google Maps** não são versionadas no repositório público. Copie o arquivo de exemplo e preencha suas chaves locais:

```bash
cp env.example.json env.json
cp env.json web/env.json
```

Para compilações nativas no Android, adicione também `GOOGLE_MAPS_API_KEY=SUA_CHAVE` no arquivo `android/local.properties` (ignorado pelo Git).

### Executar o aplicativo
```bash
# Modo direto (lê env.json / web/env.json automaticamente):
flutter run -d chrome

# Ou via definição explícita de ambiente (Web / Android / iOS):
flutter run --dart-define-from-file=env.json
```

### Executar análise estática e suíte de testes (unitários + integração)
```bash
flutter analyze
flutter test
```
