# Loads the SketchUp mock and the plugin from src/ (or $HP_SRC), plus small assert helpers.
ROOT = File.expand_path('../..', __dir__)
$LOAD_PATH.unshift(__dir__)
require 'sketchup_mock'
$LOAD_PATH.unshift(ENV['HP_SRC'] || File.join(ROOT, 'src'))
require 'hp_auto_dim'
UI.timers.clear # drop the repeating 3 s poll timer; tests call poll themselves
M = Sketchup.active_model

module Spy
  def refresh_all(*a) $stats[:refresh] += 1; super end
  def compute_line(*a) $stats[:compute_line] += 1; super end
end
HP::AutoDim.singleton_class.prepend(Spy)

$failures = 0
def check(name, cond, detail = nil)
  puts "#{cond ? 'ĐẠT ' : 'LỖI '}  #{name}#{detail.nil? ? '' : "  -> #{detail}"}"
  $failures += 1 unless cond
end
at_exit { exit(1) if $failures > 0 }

def mm(*v) Geom::Point3d.new(*v.map(&:mm)) end
def r1(v) (v.to_f * 25.4).round(1) end
def hp_groups(ents = M.entities) ents.to_a.select { |e| HP::AutoDim.hp_dim?(e) } end
def tick
  UI.run_timers
  HP::AutoDim.poll
  UI.run_timers
end
# world-space [x1, x2] of every linear dim in the HP groups, sorted
def dims_x(ents = M.entities)
  hp_groups(ents).flat_map do |g|
    t = g.transformation
    g.entities.to_a.grep(Sketchup::DimensionLinear).map { |d| [r1((t * d.p1).x), r1((t * d.p2).x)] }
  end.sort
end
def dims_z
  hp_groups.flat_map { |g| g.entities.to_a.grep(Sketchup::DimensionLinear).map { |d| [r1(d.p1.z), r1(d.p2.z)] } }.sort
end
