# Spark | Agendador de Tarefas 

O **Spark Agendador** é uma solução mobile robusta desenvolvida para a **Spark - Soluções Digitais**. O objetivo é gerenciar equipes e compromissos com hierarquia de permissões, focando na simplicidade e eficiência para grupos de TI ou atividades sociais.

## Tecnologias
- **Flutter**: UI rica e cross-platform.
- **Firebase Auth**: Autenticação segura via Google.
- **Cloud Firestore**: Banco de Dados NoSQL em tempo real.
- **Table Calendar**: Gestão visual de datas.

## Funcionalidades
- **Login Social**: Acesso rápido com conta Google.
- **Múltiplas Equipes**: Crie ou participe de diferentes núcleos (Trabalho, Futebol, etc).
- **Hierarquia (Roles)**:
    - **Editor**: Pode criar/deletar agendamentos e adicionar membros.
    - **Padrão**: Visualiza a agenda e confirma presença.
- **Check-in**: Confirmação de presença em tempo real nos eventos.
- **Foco no Futuro**: Dashboard inteligente que destaca apenas compromissos que ainda vão acontecer.

## Como rodar o projeto
1. Clone o repositório.
2. Certifique-se de ter o Flutter instalado (`flutter doctor`).
3. Crie um projeto no [Firebase Console](https://console.firebase.google.com/).
4. Adicione seu próprio `google-services.json` em `android/app/`.
5. Execute `flutter pub get`.
6. Rode com `flutter run`.

---
*Desenvolvido por Marcio Bodini Guedes - Founder da Spark - Soluções Digitais.*