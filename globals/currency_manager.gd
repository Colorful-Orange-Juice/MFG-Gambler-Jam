extends Node

# global manager that stores the player's money and free spins
# the idea is that this will be used with messenger nodes to update assets during gameplay
# scripts should change balances through the functions below, then messenger nodes
# messengers should read the values from here and send signals to the HUD and gameplay

const STARTING_MONEY : int = 0
const DEFAULT_FREE_SPINS : int = 3

var money : int = STARTING_MONEY
var free_spins : int = DEFAULT_FREE_SPINS

signal money_updated(money : int)
signal free_spins_updated(free_spins : int)

func add_money(amount : int) -> void:
	if amount <= 0:
		return
	money += amount
	money_updated.emit(money)

func add_free_spins(amount : int) -> void:
	if amount <= 0:
		return
	free_spins += amount
	free_spins_updated.emit(free_spins)

# only called when the game is over and a new game starts
# free spins carry over between days, they do not reset when the 60 second timer ends
func restart_spins() -> void:
	free_spins = DEFAULT_FREE_SPINS

# spend money without using free spins, for upgrades and other purchases
# this can be used directly from upgrade menu
func spend_money(amount : int) -> bool:
	if amount < 0 or money < amount:
		return false
	money -= amount
	money_updated.emit(money)
	return true

# free spins are used first and cover the whole cost, otherwise pay with money
# this can be used during gameplay
func pay_for_spin(cost : int) -> bool:
	if cost < 0:
		return false
	if free_spins > 0:
		free_spins -= 1
		free_spins_updated.emit(free_spins)
		return true
	return spend_money(cost)

func reset() -> void:
	money = STARTING_MONEY
	free_spins = DEFAULT_FREE_SPINS
