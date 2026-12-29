# Regras do Projeto — Coram Deo

Guia permanente para qualquer agente de IA (e para consulta rápida humana) ao trabalhar no repositório **Coram Deo** (`Bilhao/Coram-Deo`, app Flutter `coramdeo`, package `com.bilhao.coramdeo`).

Para o passo a passo completo, checklists e exemplos, leia a skill:
[`.agents/skills/coram-deo-workflow/SKILL.md`](.agents/skills/coram-deo-workflow/SKILL.md)

## Regras essenciais

1. **Idioma**
   - Textos da UI, mensagens de commit, merges, descrições de PR e comentários em português claro e natural (respeitando termos litúrgicos, latinos ou bilíngues quando fizer parte do domínio).

2. **Branches e proteção da `main`**
   - **Nunca** faça push direto na `main`.
   - **Nunca** faça merge de Pull Request sem a validação final e autorização explícita do usuário.
   - Crie uma branch por versão (`vX.Y.Z`) a partir da `main`.
   - Para cada tarefa dentro da versão, crie uma sub-branch (`feat/<tema>`, `fix/<tema>` ou `docs/<tema>`), faça commits graduais e mescle na `vX.Y.Z`.
   - Abra um **PR único** da `vX.Y.Z` para a `main` somente após a validação final do usuário.

3. **Mensagens de commit e merge**
   - Use frases simples, diretas e humanas em português.
   - **Não** use prefixos de Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, etc.).
   - Comece com verbo no presente (ex.: `Corrige contraste dos cards no tema dinâmico`).
   - Merges de sub-branches na branch de versão seguem o padrão: `Mescla <sub-branch> na <vX.Y.Z>`.

4. **Versão no `pubspec.yaml`**
   - Incremente `version: X.Y.Z+build` **apenas no commit final** da branch de versão (`Atualiza versão para X.Y.Z+build`), antes do PR para a `main`.

5. **Estilo e escopo**
   - Preserve sempre o estilo visual original, a arquitetura (`lib/app/<feature>/`, `lib/services/`, `lib/utils/`, `lib/widgets/`) e os padrões já usados no app.
   - Não refatore nem altere trechos que não foram pedidos.

6. **Qualidade e testes obrigatórios**
   - CI usa **Flutter `3.47.9`** e **Java `17`** (`.github/workflows/ci.yml` e `.github/workflows/main.yml`).
   - Antes de concluir qualquer etapa, rode `flutter analyze` (0 erros e 0 warnings) e `flutter test` (todos os testes passando).
   - Toda mudança de lógica ou correção de bug exige criar ou atualizar testes correspondentes em `test/`.

7. **Mudanças de design / UI**
   - Envie sempre prints do **antes e do depois** para validação manual do usuário.
   - Valide nos três cenários visuais: **tema claro**, **tema escuro** e **cores dinâmicas (Material You)** (atenção a `resolveDynamicColorScheme` em `lib/utils/theme_helpers.dart`).

8. **Build de teste antes do PR final**
   - Antes de abrir o PR final da versão para a `main`, gere o APK de teste (`CoramDeo-vX.Y.Z-teste.apk`) e, se útil para comparar sem sobrescrever o app instalado, o APK lado a lado (`CoramDeo-vX.Y.Z-teste-lado-a-lado.apk`), envie ao Google Drive e compartilhe o link para validação no aparelho.

9. **Roadmap no GitHub Projects**
   - Mantenha o status dos itens atualizado no board **Coram Deo - Roadmap** (`https://github.com/users/Bilhao/projects/4`): `Backlog` → `Ready` → `In progress` → `In review` → `Done`.
