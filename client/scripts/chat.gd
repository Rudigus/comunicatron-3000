class_name ChatRPC
extends PanelContainer

@onready var mensagens: VBoxContainer = $VBoxContainer/ScrollContainer/MarginContainer/Mensagens
@onready var campo_chat: LineEdit = $VBoxContainer/PanelContainer/CampoChat
@onready var scroll_container: ScrollContainer = $VBoxContainer/ScrollContainer

var mensagens_salvas = {}
var nome_dono: String
var id_destinatario: int

func _on_campo_chat_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_text_submit") and campo_chat.text != "":
		adicionar_mensagem()

# Conserta bug de não poder continuar digitando após apertar enter
func _on_campo_chat_text_submitted(new_text: String) -> void:
	campo_chat.release_focus()
	campo_chat.grab_focus.call_deferred()
	get_tree().create_timer(.01).timeout.connect(
		func () -> void:
			scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value
	)
	adicionar_mensagem_oponente.rpc_id(id_destinatario, new_text, nome_dono)
	campo_chat.text = ""

func adicionar_mensagem(nome_remetente: String = "Você", texto: String = campo_chat.text, \
		recuperando_mensagens = false):
	var nova_mensagem = Label.new()
	nova_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD
	if recuperando_mensagens:
		nova_mensagem.text = texto
	else:
		nova_mensagem.text = "%s: %s" % [nome_remetente, texto]
	mensagens.add_child(nova_mensagem)
	if recuperando_mensagens:
		return
	if mensagens_salvas.get(id_destinatario) == null:
		mensagens_salvas[id_destinatario] = [nova_mensagem.text]
	else:
		mensagens_salvas[id_destinatario].append(nova_mensagem.text)

func remover_todas_mensagens():
	for child in mensagens.get_children():
		mensagens.remove_child(child)

func recuperar_mensagens():
	var mensagens = mensagens_salvas.get(id_destinatario)
	if mensagens == null:
		return
	for mensagem in mensagens:
		adicionar_mensagem("", mensagem, true)

@rpc("any_peer", "call_remote", "reliable")
func adicionar_mensagem_oponente(mensagem, nome_remetente):
	var nova_mensagem = Label.new()
	nova_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD
	nova_mensagem.text = "%s: %s" % [nome_remetente, mensagem]
	var remote_id = multiplayer.get_remote_sender_id()
	if remote_id == id_destinatario:
		mensagens.add_child(nova_mensagem)
	if mensagens_salvas.get(remote_id) == null:
		mensagens_salvas[remote_id] = [nova_mensagem.text]
	else:
		mensagens_salvas[remote_id].append(nova_mensagem.text)
	print(mensagens_salvas[remote_id])
	
