---
name: coram-deo-workflow
description: Fluxo completo de trabalho, organização de branches, padrão de commits humanos em português, validação visual (antes/depois nos temas claro, escuro e cores dinâmicas), testes, build de APK de teste no Google Drive e atualização do roadmap do projeto Coram Deo. Use em qualquer tarefa de desenvolvimento, correção, revisão, design, teste ou release neste repositório.
---

# Workflow e Padrões do Projeto — Coram Deo

Este documento reúne todas as preferências de organização, código, validação e entrega do projeto **Coram Deo** (`Bilhao/Coram-Deo`, app Flutter `coramdeo`, package Android `com.bilhao.coramdeo`).

Ele foi escrito para servir como **fonte única de verdade** tanto para consulta do mantenedor quanto para orientar qualquer agente de IA sem precisar repetir estas instruções em toda conversa.

---

## 1. Regras inegociáveis

- **Nunca** faça push direto na branch `main`.
- **Nunca** faça merge de Pull Request sem a validação final e aprovação explícita do usuário.
- **Nunca** altere `version:` em `pubspec.yaml` antes do commit final da branch de versão.
- **Nunca** refatore partes do app que não foram solicitadas; preserve sempre o estilo visual e os padrões originais.
- **Sempre** mantenha textos da UI, commits, merges e PRs em português claro, direto e humano (sem prefixos `feat:`, `fix:`, `chore:`, `docs:`, etc.).
- **Sempre** envie prints de **antes e depois** em mudanças visuais/UI, cobrindo **tema claro**, **tema escuro** e **cores dinâmicas (Material You)**.

---

## 2. Fluxo de branches e versões

O repositório usa **uma branch de integração por versão**, com **sub-branches temáticas** e um **único Pull Request final para a `main`**:

```text
main
 └── v1.0.7                              (branch da versão)
      ├── feat/novas-oracoes-oficiais    (sub-branch da tarefa 1)
      ├── fix/ajuste-layout-oracoes      (sub-branch da tarefa 2)
      └── docs/atualiza-roadmap          (sub-branch de docs, se houver)
```

### Passo a passo

1. Atualize a base e crie a branch da versão a partir da `main`:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b vX.Y.Z
   ```
2. Para cada mudança ou correção dentro da versão, crie uma sub-branch a partir da `vX.Y.Z`:
   - `feat/<tema-curto>` para novas funcionalidades
   - `fix/<tema-curto>` para correções de bugs ou ajustes visuais
   - `docs/<tema-curto>` para documentação, regras ou guias
   > Exemplo real da v1.0.6: `feat/modos-exibicao-devocionario`, `fix/progresso-cores-dinamicas`, `fix/plano-de-vida-notificacoes`, `fix/settings-exame-offline`, `fix/backup-e-exclusao-conta`, `fix/busca-global`, `fix/biblia-livros-home`, `fix/ci-e-teste-santo`.
3. Faça **commits graduais e atômicos** conforme cada parte funcional é concluída e verificada.
4. Após validar a sub-branch (análise, testes e prints se houver UI), mescle-a na branch da versão com `--no-ff` e mensagem humana:
   ```bash
   git checkout vX.Y.Z
   git merge --no-ff feat/<tema-curto> -m "Mescla feat/<tema-curto> na vX.Y.Z"
   ```
5. Quando todas as entregas da versão estiverem concluídas e validadas:
   - Gere os APKs de teste e envie ao Google Drive (veja Seção 6).
   - No **commit final** da branch `vX.Y.Z`, atualize `version:` em `pubspec.yaml` (incrementando `versionName` e `versionCode` após o `+`):
     ```text
     Atualiza versão para X.Y.Z+build
     ```
6. **Somente após a validação final do usuário**, abra um **único Pull Request** de `vX.Y.Z` para `main`.
7. **Somente após o usuário autorizar**, faça o merge do PR na `main`.

> Observação sobre uma alteração isolada fora de uma versão em andamento (ex.: documentação ou configuração de ambiente): use uma branch dedicada (`docs/<tema>` ou `chore/<tema>`) saindo da `main` e aguarde aprovação antes de abrir/mesclar o PR.

---

## 3. Padrão de mensagens de commit e PR

### Commits
- Escreva em **português**, no presente do indicativo, de forma simples, direta e natural — como uma pessoa explicaria a mudança rapidamente.
- **Sem** prefixos técnicos (`feat:`, `fix:`, `refactor:`, `chore:`, `docs:`, `test:`).
- Explique *o que* mudou (e o motivo curto, quando ajudar).

**Bons exemplos (tirados do histórico real do repo):**
- `Preenche papéis surfaceContainer no tema dinâmico para restaurar contraste de cards e progresso`
- `Adapta categorias de Orações ao Devocionário e limpa cabeçalho de Favoritas`
- `Adiciona abas Todas e Categorias com cartões expansíveis e lazy loading em Orações`
- `Protege leitura da Bíblia e livros, ajusta biometria da Home e centraliza User-Agent`
- `Corrige datas, IDs e dias da semana nas notificações e suaviza progresso do Plano de Vida`
- `Substitui alertas bloqueantes por banner offline e corrige seletor de cor, Exame e timeouts`
- `Mescla fix/progresso-cores-dinamicas na v1.0.6`
- `Atualiza versão para 1.0.6+43`

**A evitar:**
- `fix(theme): resolve surfaceContainer roles issue`
- `WIP`, `ajustes`, `update`, `correção`

### Descrição de Pull Request
Inclua de forma clara e enxuta:
- Resumo das mudanças incluídas na versão.
- Lista das sub-branches/entregas mescladas.
- Resultado de `flutter analyze` e `flutter test` (e observação sobre eventuais `info` de depreciação se a versão local do Flutter diferir do CI).
- Prints de **antes e depois** (claro, escuro e cores dinâmicas) quando houver alterações visuais.
- Links dos APKs de teste no Google Drive.

---

## 4. Estilo visual, arquitetura e código

- **Arquitetura existente** (manter consistência):
  - `lib/app/<feature>/` — geralmente organizado com `data.dart`, `provider.dart`, `page.dart` (e `model.dart` / `widgets/` quando aplicável).
  - `lib/services/` — serviços compartilhados (autenticação, backup/sincronização em nuvem, download da Bíblia, etc.).
  - `lib/utils/` — utilitários, rotas, notificações, constantes e `theme_helpers.dart`.
  - `lib/widgets/` — componentes reutilizáveis (ex.: `offline_status_banner.dart`).
  - `test/` — espelha as pastas de `lib/` (`auth`, `biblia`, `calendario`, `data_integrity`, `liturgia`, `livros`, `oracoes`, `plano_de_vida`, `santo_do_dia`, `search`, `services`, `theme`, `utils`, `widgets`).
- **Estilo original do app**:
  - Material 3 (`useMaterial3: true`), `Provider` (`MultiProvider` em `lib/main.dart`).
  - Tema estático usa `ColorScheme.fromSeed` com `DynamicSchemeVariant.fidelity`.
  - Tema dinâmico usa `resolveDynamicColorScheme(...)` em `lib/utils/theme_helpers.dart` para garantir contraste nos papéis `surfaceContainer*` (o pacote `dynamic_color` 1.8.x deixa esses papéis iguais a `surface`).
  - Reutilize componentes, tipografia, espaçamentos, cores e comportamentos existentes antes de criar novos.
- **Mudanças cirúrgicas**: altere apenas o necessário para cumprir a tarefa; evite reorganizar ou reformatar código não relacionado.
- **Idioma no código e na UI**: português natural nos textos voltados ao usuário e comentários úteis; preserve termos litúrgicos, latinos ou bilíngues quando fizer parte do conteúdo do app.

---

## 5. Verificações obrigatórias de qualidade e testes

O CI do repositório (`.github/workflows/ci.yml` e `.github/workflows/main.yml`) usa:
- **Flutter**: `3.47.9` (stable)
- **Java**: `17.x` (Zulu)

Sempre antes de concluir uma sub-branch ou abrir PR:

1. Instalar dependências (se necessário):
   ```bash
   flutter pub get
   ```
2. Rodar análise estática — exigir **0 erros e 0 warnings**:
   ```bash
   flutter analyze
   ```
   *(Se o ambiente local usar uma versão diferente de Flutter, registre eventuais avisos `info` de depreciação ao reportar o resultado.)*
3. Rodar a suíte completa de testes — exigir **100% passando**:
   ```bash
   flutter test
   ```
4. **Cobertura de mudanças**:
   - Toda nova lógica ou correção de bug deve vir acompanhada de testes criados ou atualizados na pasta correspondente dentro de `test/`.

---

## 6. Validação visual (mudanças de UI / design)

Sempre que uma tarefa alterar layout, cores, tipografia, ícones, espaçamentos, componentes ou fluxo visual:

1. Capture o print do **antes** (estado atual na base) e do **depois** (com a alteração aplicada).
2. Cubra os **3 modos visuais**:
   - **Tema claro**
   - **Tema escuro**
   - **Cores dinâmicas (Material You)** — verifique especialmente contraste de cards, fundos, textos secundários e trilhos de barras de progresso.
3. Envie os prints ao usuário de forma organizada (identificando tela, tema e antes/depois) e **aguarde a validação manual** antes de prosseguir para o merge final.
4. Caso não haja emulador/dispositivo disponível no ambiente atual, deixe isso explícito e combine com o usuário (por exemplo, via golden/widget test renderizado ou teste com o APK no aparelho).

---

## 7. Build de teste e Google Drive (pré-PR final)

Antes de abrir o PR final da versão para a `main`:

1. Gere o APK de teste da versão:
   - Nome padrão: `CoramDeo-vX.Y.Z-teste.apk`
2. Quando for útil comparar a versão nova lado a lado com o app já instalado no celular (sem sobrescrever `com.bilhao.coramdeo`):
   - Gere também `CoramDeo-vX.Y.Z-teste-lado-a-lado.apk` (com um sufixo temporário no `applicationId` **apenas durante o build local**, garantindo que essa mudança **não** seja commitada no repositório!).
3. Envie o(s) APK(s) para o **Google Drive** e compartilhe os links com o usuário para teste no aparelho real.
4. **Lembrete sobre release oficial**: quando o PR for mergeado na `main` (alterando arquivos além de `**.md` e `docs/**`), o workflow `.github/workflows/main.yml` executa automaticamente o build de release (`--split-per-abi` + `.aab`) e cria/atualiza a GitHub Release usando a tag exata de `version:` em `pubspec.yaml`.

---

## 8. Roadmap no GitHub Projects

Board oficial: **[Coram Deo - Roadmap](https://github.com/users/Bilhao/projects/4)** (projeto `4` do usuário `Bilhao`).

Campos disponíveis no board:
- **Status**: `Backlog` | `Ready` | `In progress` | `In review` | `Done`
- **Priority**: `P0` | `P1` | `P2`
- **Size**: `XS` | `S` | `M` | `L` | `XL`

Fluxo de atualização:
- Ao iniciar o trabalho de um item → mover para `In progress`.
- Ao terminar o código, passar nos testes e enviar prints/APK para validação ou PR → mover para `In review`.
- Após o merge final na `main` e release validada → mover para `Done`.

---

## 9. Checklists rápidos

### Ao finalizar cada sub-branch (`feat/` ou `fix/`)
- [ ] Mudança restrita ao escopo pedido, preservando o estilo original do app.
- [ ] Testes criados/atualizados em `test/` para a lógica ou correção.
- [ ] `flutter analyze` sem erros nem warnings.
- [ ] `flutter test` com todos os testes passando.
- [ ] Se mexeu em UI: prints de **antes e depois** nos temas **claro**, **escuro** e **cores dinâmicas** enviados para validação manual.
- [ ] Commits graduais, simples e humanos em português (sem `feat:`/`fix:`).
- [ ] Merge na branch da versão com `Mescla <sub-branch> na <vX.Y.Z>`.
- [ ] Status do item atualizado no roadmap do GitHub Projects.

### Antes do PR final da versão (`vX.Y.Z` → `main`)
- [ ] Todas as sub-branches mescladas na `vX.Y.Z`.
- [ ] `flutter analyze` e `flutter test` passando na `vX.Y.Z`.
- [ ] APK de teste (`CoramDeo-vX.Y.Z-teste.apk`, e opcionalmente o lado a lado) gerado e enviado ao Google Drive.
- [ ] Nenhuma alteração temporária de `applicationId` commitada no repositório.
- [ ] `version:` em `pubspec.yaml` atualizado **no commit final** (`Atualiza versão para X.Y.Z+build`).
- [ ] Validação final do usuário recebida antes de abrir/mergear o PR para a `main`.

---

## 10. Como reutilizar este guia com outros agentes de IA

- **No próprio repositório**: agentes compatíveis com `AGENTS.md` (como Antigravity, Codex, Cursor e similares) carregam automaticamente o resumo da raiz e encontram esta skill em `.agents/skills/coram-deo-workflow/SKILL.md`.
- **Em qualquer outro chat ou ferramenta de IA**: basta mencionar ou colar o conteúdo de `AGENTS.md` e `.agents/skills/coram-deo-workflow/SKILL.md` no início da conversa dizendo: *"Siga exatamente o fluxo e as regras deste guia no repositório Coram Deo."*
