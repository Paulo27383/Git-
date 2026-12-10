extends Node
## Local two-device session layer for WYZEN KILLER.
## Wi-Fi LAN transport uses ENet/UDP. Bluetooth and QR camera integration
## require Android native plugins and are deliberately not faked here.

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)
signal invite_ready(invite_text: String)

const DEFAULT_PORT := 24567
const MAX_REMOTE_PLAYERS := 1
const PROTOCOL_VERSION := 1

var peer: ENetMultiplayerPeer
var is_host := false
var invite_code := ""
var host_address := ""
var connection_status := "offline"

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func create_wifi_room(port: int = DEFAULT_PORT) -> Error:
	disconnect_session()
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_server(port, MAX_REMOTE_PLAYERS)
	if result != OK:
		_set_status("Não foi possível criar a sala Wi-Fi (%s)." % error_string(result))
		peer = null
		return result
	multiplayer.multiplayer_peer = peer
	is_host = true
	invite_code = _make_invite_code()
	host_address = _get_lan_ipv4()
	_set_status("Sala criada. Aguarda o outro telefone.")
	var invite := "WYZENKILLER://join?v=%d&host=%s&port=%d&code=%s" % [PROTOCOL_VERSION, host_address, port, invite_code]
	invite_ready.emit(invite)
	return OK

func join_wifi_room(address: String, port: int = DEFAULT_PORT, code: String = "") -> Error:
	disconnect_session()
	var clean_address := address.strip_edges()
	if clean_address.is_empty() or not clean_address.is_valid_ip_address():
		_set_status("Introduz um endereço IPv4 válido da mesma rede Wi-Fi.")
		return ERR_INVALID_PARAMETER
	peer = ENetMultiplayerPeer.new()
	var result := peer.create_client(clean_address, port)
	if result != OK:
		_set_status("Não foi possível iniciar a ligação (%s)." % error_string(result))
		peer = null
		return result
	multiplayer.multiplayer_peer = peer
	is_host = false
	host_address = clean_address
	invite_code = code
	_set_status("A ligar ao anfitrião...")
	return OK

func join_from_invite(invite_text: String) -> Error:
	var parsed := invite_text.strip_edges()
	if not parsed.begins_with("WYZENKILLER://join?"):
		_set_status("Este QR não é um convite WYZEN KILLER válido.")
		return ERR_INVALID_DATA
	var query := parsed.get_slice("?", 1)
	var values: Dictionary = {}
	for part in query.split("&"):
		var pair := part.split("=", true, 1)
		if pair.size() == 2:
			values[pair[0]] = pair[1].uri_decode()
	if int(values.get("v", 0)) != PROTOCOL_VERSION:
		_set_status("Versão do convite incompatível.")
		return ERR_INVALID_DATA
	return join_wifi_room(str(values.get("host", "")), int(values.get("port", DEFAULT_PORT)), str(values.get("code", "")))

func disconnect_session() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peer = null
	is_host = false
	invite_code = ""
	host_address = ""
	_set_status("Desconectado.")

func get_local_ipv4_addresses() -> PackedStringArray:
	var found := PackedStringArray()
	for address in IP.get_local_addresses():
		if address.contains(".") and not address.begins_with("127.") and not address.begins_with("169.254."):
			found.append(address)
	return found

func _get_lan_ipv4() -> String:
	var addresses := get_local_ipv4_addresses()
	return addresses[0] if not addresses.is_empty() else ""

func _make_invite_code() -> String:
	var chars := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var result := ""
	for i in range(6):
		result += chars[randi() % chars.length()]
	return result

func _set_status(message: String) -> void:
	connection_status = message
	status_changed.emit(message)

func _on_peer_connected(id: int) -> void:
	peer_joined.emit(id)
	_set_status("Outro telefone ligado. Jogadores: 2.")

func _on_peer_disconnected(id: int) -> void:
	peer_left.emit(id)
	_set_status("O outro telefone saiu da partida.")

func _on_connected() -> void:
	_set_status("Ligação Wi-Fi estabelecida.")

func _on_connection_failed() -> void:
	disconnect_session()
	_set_status("Falha na ligação. Confirma se ambos estão na mesma rede Wi-Fi.")

func _on_server_disconnected() -> void:
	disconnect_session()
	_set_status("A sala foi encerrada pelo anfitrião.")
