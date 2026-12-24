[English](README.md) · [Русский](README.ru.md) · [简体中文](README.zh-Hans.md) · [Español](README.es.md) · **Português**

<img align="right" width="108" src="Resources/Owl.png" alt="RedEyes">

# RedEyes

Mantenha o MacBook ativo enquanto o Codex trabalha ou você carrega um Android por USB, mesmo com a tampa fechada.

**[Baixar para Apple Silicon](https://github.com/cnc-club/RedEyes/releases/latest/download/RedEyes-Mac-arm64.zip)** · [SHA-256](https://github.com/cnc-club/RedEyes/releases/latest/download/SHA256SUMS.txt) · [0BSD](LICENSE)

| Sessões ativas | Temporizador de carga |
| :---: | :---: |
| <img src="docs/screenshots/pt-active.png" width="348" alt="Sessões ativas"> | <img src="docs/screenshots/pt-phone.png" width="348" alt="Temporizador de carga"> |

As capturas do aplicativo usam dados de exemplo.

## Primeiros passos

1. É necessário um MacBook com chip Apple (M1 ou posterior) e macOS 14 ou posterior. Descompacte o ZIP e mova RedEyes.app para Aplicativos. A compilação tem assinatura local e não foi autenticada pela Apple. O macOS pode pedir confirmação. Você também pode compilar o código.
2. Clique na coruja no Dock ou na barra de menus. Clique em **Configurar** e autorize uma vez o serviço no macOS. Aguarde a mensagem **Já pode fechar a tampa**.
3. Inicie uma tarefa local do Codex. Tarefas agendadas, abas inativas e tarefas concluídas ou interrompidas não impedem o repouso. Quando a última terminar, o RedEyes permitirá o repouso se a carga não estiver ativa.
4. Conecte o Android via USB antes de fechar a tampa e verifique a carga no celular. Se o cabo só carregar ou o aparelho não for detectado, use o **Temporizador de carga** de 30 minutos a 4 horas. Um celular detectado mantém o Mac ativo até ser desconectado, mesmo com 100% de carga. O temporizador é independente. O RedEyes não controla a potência USB nem lê a bateria do celular.
5. Escolha o idioma na engrenagem. A abertura ao iniciar sessão vem ativada. Fechar a janela mantém o app em execução. Desative o interruptor principal ou saia com ⌘Q para permitir o repouso. Outros apps ainda podem impedi-lo.

## Energia e privacidade

Mantenha o Mac ventilado e fora da mochila enquanto estiver ativo. O RedEyes permite o repouso em temperatura crítica ou quando a bateria chega a 10% ou menos fora da tomada. Ao fechar a tampa, o RedEyes apaga a tela integrada se ela continuar acesa. Se houver um monitor externo, o macOS gerencia as telas.

O RedEyes consulta os estados e os bloqueios de sessões locais do Codex e os descritores USB. Não lê mensagens, não faz solicitações de rede nem exige depuração USB. O formato interno do Codex pode mudar. Se o status não estiver disponível, verifique antes de fechar a tampa.

Apenas o serviço é executado como administrador. Ele altera temporariamente SleepDisabled e restaura o ajuste quando a conexão termina ou o app trava. O serviço permanece instalado após reiniciar. Para desinstalar, desative a abertura ao iniciar sessão, escolha **Remover serviço** na engrenagem, saia e mova o app para o Lixo.

## Compilação e testes

Instale as ferramentas de linha de comando da Apple e execute estes comandos na pasta do projeto.

```sh
./build.sh
./test.sh
open RedEyes.app
```

## Licença

[Zero-Clause BSD](LICENSE) · [cnc-club/RedEyes](https://github.com/cnc-club/RedEyes)

Se distribuir ou modificar o RedEyes, agradecemos um link para o projeto original. É totalmente opcional.
