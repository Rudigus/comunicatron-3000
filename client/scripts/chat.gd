class_name ChatRPC
extends PanelContainer

@onready var mensagens: VBoxContainer = $VBoxContainer/ScrollContainer/MarginContainer/Mensagens
@onready var campo_chat: LineEdit = $VBoxContainer/PanelContainer/CampoChat
@onready var scroll_container: ScrollContainer = $VBoxContainer/ScrollContainer

var mensagens_salvas = {}
var nome_dono: String

func _on_campo_chat_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_text_submit") and campo_chat.text != "":
		var nova_mensagem = Label.new()
		nova_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD
		nova_mensagem.text = "Você: %s" % campo_chat.text
		mensagens.add_child(nova_mensagem)

# Conserta bug de não poder continuar digitando após apertar enter
func _on_campo_chat_text_submitted(new_text: String) -> void:
	campo_chat.release_focus()
	campo_chat.grab_focus.call_deferred()
	get_tree().create_timer(.01).timeout.connect(
		func () -> void:
			scroll_container.scroll_vertical = scroll_container.get_v_scroll_bar().max_value
	)
	adicionar_mensagem_oponente.rpc(new_text, nome_dono)
	#print(multiplayer.get_peers())
	#if mensagens_salvas.get(remote_id) == null:
		#mensagens_salvas[remote_id] = [nova_mensagem]
	#else:
		#mensagens_salvas[remote_id].append(nova_mensagem)
	campo_chat.text = ""

@rpc("any_peer", "call_remote", "reliable")
func adicionar_mensagem_oponente(mensagem, nome_remetente):
	var nova_mensagem = Label.new()
	nova_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD
	nova_mensagem.text = "%s: %s" % [nome_remetente, mensagem]
	mensagens.add_child(nova_mensagem)
	var remote_id = multiplayer.get_remote_sender_id()
	if mensagens_salvas.get(remote_id) == null:
		mensagens_salvas[remote_id] = [nova_mensagem]
	else:
		mensagens_salvas[remote_id].append(nova_mensagem)
	print(mensagens_salvas[remote_id])
