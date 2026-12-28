# Direção de áudio — Cabana na mata
A versão usa sons locais importados dos dois pacotes fornecidos pelo proprietário. 
O diretório som/licenciado é excluído do Git público. Para reproduzir a versão completa, execute:
```
python importar_sons.py ZombieHorrorPackageFree.zip zombie_apocalypse_sfx_96_2026-12.zip
```
Requer ffmpeg. Sem os pacotes, os sons originais do projeto continuam funcionando.
Catastic: Zombie Sound Pack — Free Version (vozes, carne, quedas, mordidas e tecido).
SdavGha: Zombie Apocalypse SFX (pistola, recarga, disparo vazio, voz do sobrevivente); gerados com IA. Powered by Stability AI.
Não redistribuir arquivos de áudio separadamente. A integração em jogos é permitida; os arquivos importados não são incluídos no Git público.
A revisão usa o disparo de arma curta mais grave disponível no pacote (revolver_shot), eventos individuais de step_debris e shell_casings, e as vozes zombie_moan_low, zombie_growl, zombie_snarl e zombie_hurt. Os demais efeitos de contato gravados do Catastic permanecem. Evitam-se passos de concreto, alarmes, sirenes, hordas invisíveis e música de combate. A cápsula toca somente no primeiro contato com o chão.

Correção do disparo: substituído o efeito gerado por IA por "9mm pistol shot" de michorvath, Freesound, CC0 1.0 — https://freesound.org/s/427592/. Início aparado em 112 ms, nível ajustado, restante da gravação preservado. O código usa esta gravação diretamente, independentemente dos pacotes importados.
