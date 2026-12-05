extends SceneTree

const BenchmarkScript := preload("res://scripts/rpg_balance_benchmark.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var output_path := ".agent/evidence/rpg-battle-balance-v1.json"
	if not args.is_empty():
		output_path = args[0]
	var benchmark = BenchmarkScript.new()
	var report: Dictionary = benchmark.run_matrix()
	var output := FileAccess.open(output_path, FileAccess.WRITE)
	if output == null:
		push_error("Could not write RPG balance report: %s" % output_path)
		quit(1)
		return
	output.store_string(JSON.stringify(report, "\t") + "\n")
	output.close()
	print("benchmark_rpg_battle: matches=%d timeouts=%d draws=%d blue=%d red=%d sha256=%s output=%s" % [
		int(report.matches.total), int(report.matches.timeouts), int(report.matches.draws),
		int(report.matches.blue_wins), int(report.matches.red_wins), str(report.report_sha256), output_path
	])
	quit(0)
