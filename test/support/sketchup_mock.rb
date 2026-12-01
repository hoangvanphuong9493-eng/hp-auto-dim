# Minimal SketchUp Ruby API mock: enough to load HP Auto Dim and run its tools,
# automatic updates, observers and settings dialog outside SketchUp.
$stats = Hash.new(0)

class Numeric
  def mm; to_f / 25.4; end
  def to_mm; to_f * 25.4; end
  def to_l; to_f; end
end

class String
  def to_l; Float(self) / 25.4; end
end

module Geom
  class Vector3d
    attr_reader :x, :y, :z
    def initialize(x = 0, y = 0, z = 0)
      x, y, z = x if x.is_a?(Array)
      @x, @y, @z = x.to_f, y.to_f, z.to_f
    end
    def +(o) Vector3d.new(@x + o.x, @y + o.y, @z + o.z) end
    def -(o) Vector3d.new(@x - o.x, @y - o.y, @z - o.z) end
    def dot(o) @x * o.x + @y * o.y + @z * o.z end
    def cross(o) Vector3d.new(@y * o.z - @z * o.y, @z * o.x - @x * o.z, @x * o.y - @y * o.x) end
    def length; Math.sqrt(dot(self)); end
    def normalize
      l = length
      l < 1e-15 ? Vector3d.new(0, 0, 0) : Vector3d.new(@x / l, @y / l, @z / l)
    end
    def parallel?(o) cross(o).length < 1e-9 * [length * o.length, 1e-30].max end
    def axes
      z = normalize
      ref = z.z.abs < 0.9 ? Vector3d.new(0, 0, 1) : Vector3d.new(1, 0, 0)
      xa = ref.cross(z).normalize
      [xa, z.cross(xa), z]
    end
    def to_a; [@x, @y, @z]; end
  end

  class Point3d
    attr_reader :x, :y, :z
    def initialize(x = 0, y = 0, z = 0)
      x, y, z = x if x.is_a?(Array)
      @x, @y, @z = x.to_f, y.to_f, z.to_f
    end
    def +(v) Point3d.new(@x + v.x, @y + v.y, @z + v.z) end
    def -(o)
      o.is_a?(Point3d) ? Vector3d.new(@x - o.x, @y - o.y, @z - o.z) : Point3d.new(@x - o.x, @y - o.y, @z - o.z)
    end
    def distance(o) (self - o).length end
    def ==(o) o.is_a?(Point3d) && distance(o) < 1e-9 end
    def to_a; [@x, @y, @z]; end
  end

  class Transformation
    attr_reader :m # row-major 3x4
    def initialize(m = nil)
      @m = m || [[1.0, 0, 0, 0], [0, 1.0, 0, 0], [0, 0, 1.0, 0]]
    end
    def self.translation(v) new([[1.0, 0, 0, v.x], [0, 1.0, 0, v.y], [0, 0, 1.0, v.z]]) end
    def self.scaling(sx, sy = sx, sz = sx) new([[sx.to_f, 0, 0, 0], [0, sy.to_f, 0, 0], [0, 0, sz.to_f, 0]]) end
    def identity?
      (0..2).all? { |i| (0..3).all? { |j| (@m[i][j] - (i == j ? 1.0 : 0.0)).abs < 1e-12 } }
    end
    def *(o)
      case o
      when Point3d
        Point3d.new(*(0..2).map { |i| @m[i][0] * o.x + @m[i][1] * o.y + @m[i][2] * o.z + @m[i][3] })
      when Vector3d
        Vector3d.new(*(0..2).map { |i| @m[i][0] * o.x + @m[i][1] * o.y + @m[i][2] * o.z })
      when Transformation
        Transformation.new((0..2).map do |i|
          (0..3).map do |j|
            v = (0..2).sum { |k| @m[i][k] * o.m[k][j] }
            j == 3 ? v + @m[i][3] : v
          end
        end)
      end
    end
    def inverse
      a = @m
      det = a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1]) - a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0]) +
            a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0])
      inv = [
        [(a[1][1] * a[2][2] - a[1][2] * a[2][1]) / det, (a[0][2] * a[2][1] - a[0][1] * a[2][2]) / det, (a[0][1] * a[1][2] - a[0][2] * a[1][1]) / det],
        [(a[1][2] * a[2][0] - a[1][0] * a[2][2]) / det, (a[0][0] * a[2][2] - a[0][2] * a[2][0]) / det, (a[0][2] * a[1][0] - a[0][0] * a[1][2]) / det],
        [(a[1][0] * a[2][1] - a[1][1] * a[2][0]) / det, (a[0][1] * a[2][0] - a[0][0] * a[2][1]) / det, (a[0][0] * a[1][1] - a[0][1] * a[1][0]) / det]
      ]
      t = (0..2).map { |i| -(0..2).sum { |k| inv[i][k] * a[k][3] } }
      Transformation.new((0..2).map { |i| inv[i] + [t[i]] })
    end
    def xscale; Vector3d.new(@m[0][0], @m[1][0], @m[2][0]).length; end
    def yscale; Vector3d.new(@m[0][1], @m[1][1], @m[2][1]).length; end
    def zscale; Vector3d.new(@m[0][2], @m[1][2], @m[2][2]).length; end
    def to_a
      [@m[0][0], @m[1][0], @m[2][0], 0.0, @m[0][1], @m[1][1], @m[2][1], 0.0,
       @m[0][2], @m[1][2], @m[2][2], 0.0, @m[0][3], @m[1][3], @m[2][3], 1.0]
    end
  end

  class BoundingBox
    def initialize; @min = nil; @max = nil; end
    def add(*pts)
      pts.flatten.each do |p|
        if p.is_a?(BoundingBox)
          add(p.min, p.max) unless p.empty?
          next
        end
        if @min.nil?
          @min = p.to_a.dup
          @max = p.to_a.dup
        else
          @min = (0..2).map { |i| [@min[i], p.to_a[i]].min }
          @max = (0..2).map { |i| [@max[i], p.to_a[i]].max }
        end
      end
      self
    end
    def empty?; @min.nil?; end
    def min; Point3d.new(*@min); end
    def max; Point3d.new(*@max); end
    def width; @max[0] - @min[0]; end
    def height; @max[1] - @min[1]; end
    def depth; @max[2] - @min[2]; end
    def center; Point3d.new(*(0..2).map { |i| (@min[i] + @max[i]) / 2 }); end
    def corner(i)
      Point3d.new(i & 1 == 0 ? @min[0] : @max[0], i & 2 == 0 ? @min[1] : @max[1], i & 4 == 0 ? @min[2] : @max[2])
    end
    def contains?(p)
      (0..2).all? { |i| v = p.to_a[i]; v >= @min[i] - 1e-9 && v <= @max[i] + 1e-9 }
    end
  end

  def self.closest_points(line1, line2)
    p1, d1 = line1
    p2, d2 = line2
    w = p1 - p2
    a = d1.dot(d1); b = d1.dot(d2); c = d2.dot(d2); d = d1.dot(w); e = d2.dot(w)
    den = a * c - b * b
    return nil if den.abs < 1e-12
    s = (b * e - c * d) / den
    t = (a * e - b * d) / den
    [p1 + Vector3d.new(d1.x * s, d1.y * s, d1.z * s), p2 + Vector3d.new(d2.x * t, d2.y * t, d2.z * t)]
  end

  def self.intersect_line_plane(line, plane)
    p, d = line
    o, n = plane
    den = d.dot(n)
    return nil if den.abs < 1e-12
    t = (o - p).dot(n) / den
    p + Vector3d.new(d.x * t, d.y * t, d.z * t)
  end
end

ORIGIN = Geom::Point3d.new(0, 0, 0)
X_AXIS = Geom::Vector3d.new(1, 0, 0)
Y_AXIS = Geom::Vector3d.new(0, 1, 0)
Z_AXIS = Geom::Vector3d.new(0, 0, 1)
MF_CHECKED = 8
MF_UNCHECKED = 0
MB_OK = 0
MB_YESNO = 4
IDYES = 6
IDNO = 7
VK_UP = 38
VK_DOWN = 40
COPY_MODIFIER_KEY = 17

$loaded_files = {}
def file_loaded?(f) $loaded_files[f] end
def file_loaded(f) $loaded_files[f] = true end

module UI
  @timers = {}
  @next = 0
  @messages = []
  @menus = []
  @toolbars = []
  @dialogs = []
  @messagebox_answer = IDYES
  class << self
    attr_reader :timers, :messages, :menus, :toolbars, :dialogs
    attr_accessor :messagebox_answer
    def start_timer(_s, repeat = false, &blk)
      @next += 1
      @timers[@next] = [blk, repeat]
      @next
    end
    def stop_timer(id) @timers.delete(id) end
    # run pending one-shot timers (repeating ones are dropped: tests call poll directly)
    def run_timers
      guard = 0
      until @timers.empty?
        id, (blk, _repeat) = @timers.first
        @timers.delete(id)
        blk.call
        guard += 1
        raise 'timer loop' if guard > 100
      end
    end
    def messagebox(msg, _type = MB_OK)
      @messages << msg.to_s
      $stats[:messagebox] += 1
      @messagebox_answer
    end
    def inputbox(*_a) nil end
    def menu(_n) Menu.new(self) end
    def add_context_menu_handler(&_b) end
    def beep; end
    def register_menu(m) @menus << m; m end
  end

  class Menu
    attr_reader :items
    def initialize(reg = nil) @items = []; reg.register_menu(self) if reg end
    def add_submenu(n) m = Menu.new; @items << [:submenu, n, m]; m end
    def add_item(c = nil, &_b) @items << [:item, c.is_a?(Command) ? c.title : c, c]; @items.size end
    def add_separator; @items << [:separator] end
    def labels; @items.flat_map { |k, n, m| k == :submenu ? [n] + m.labels : (k == :item ? [n] : []) }; end
  end

  class Command
    attr_accessor :tooltip, :status_bar_text, :small_icon, :large_icon
    attr_reader :title
    def initialize(title, &b) @title = title; @b = b end
    def set_validation_proc(&_b) end
    def call; @b.call; end
  end

  class Toolbar
    attr_reader :items, :name
    def initialize(n) @name = n; @items = []; UI.toolbars << self end
    def add_item(c) @items << c end
    def add_separator; @items << :separator end
    def restore; end
    def show; end
  end

  class HtmlDialog
    STYLE_DIALOG = 0
    attr_reader :options, :file, :callbacks, :scripts
    def initialize(opts) @options = opts; @callbacks = {}; @scripts = []; @visible = false; UI.dialogs << self end
    def set_file(f) @file = f end
    def add_action_callback(n, &b) @callbacks[n] = b end
    def execute_script(js) @scripts << js end
    def set_on_closed(&b) @on_closed = b end
    def center; end
    def show; @visible = true end
    def visible?; @visible end
    def bring_to_front; end
    def close; @visible = false; @on_closed.call if @on_closed end
    def trigger(name, *args) @callbacks.fetch(name).call(nil, *args) end
  end
end

class SketchupExtension
  attr_accessor :version, :creator, :copyright, :description
  def initialize(_n, path) @path = path end
end

module Sketchup
  @prefs = {}
  class << self
    attr_accessor :active_model, :status_text, :vcb_label, :vcb_value
    def read_default(_s, k, d = nil) $stats[:read_default] += 1; @prefs.key?(k) ? @prefs[k] : d end
    def write_default(_s, k, v) @prefs[k] = v end
    def version; '23.0.419'; end
    def format_length(l) "#{(l.to_f * 25.4).round(1)}mm" end
    def add_observer(_o) true end
    def register_extension(ex, _l) require ex.instance_variable_get(:@path) end
  end

  $pid = 0
  class Entity
    attr_accessor :parent_entities
    def persistent_id; @pid ||= ($pid += 1); end
    def valid?; !@erased; end
    def erased!; @erased = true; end
    def get_attribute(d, k, default = nil) ((@attrs ||= {})[d] || {}).fetch(k, default) end
    def set_attribute(d, k, v) ((@attrs ||= {})[d] ||= {})[k] = v end
    def delete_attribute(d, k = nil) ((@attrs ||= {})[d] || {}).delete(k) end
    def model; Sketchup.active_model; end
  end

  class Drawingelement < Entity
    attr_accessor :material
    attr_reader :layer
    def parent; parent_entities && parent_entities.parent; end
    def layer=(l) @layer = l; parent_entities.modified(self) if parent_entities end
    def hidden=(v) @hidden = v; parent_entities.modified(self) if parent_entities end
    def hidden?; @hidden ? true : false; end
    def visible?; !hidden?; end
    def erase!; parent_entities.erase_entities([self]); end
  end

  class Vertex < Entity
    attr_reader :position
    def initialize(p) @position = p end
  end

  class Edge < Drawingelement
    attr_reader :start, :end
    def initialize(a, b) @start = a; @end = b end
    def curve; nil; end
    def length; @start.position.distance(@end.position); end
    def line; [@start.position, (@end.position - @start.position).normalize]; end
    def bounds; Geom::BoundingBox.new.add(@start.position, @end.position); end
  end

  class Loop
    attr_reader :vertices, :edges
    def initialize(v, e) @vertices = v; @edges = e end
    def outer?; true; end
  end

  class Face < Drawingelement
    PointUnknown = 0
    PointInside = 1
    PointOnVertex = 2
    PointOnEdge = 4
    PointOutside = 16
    attr_reader :vertices, :edges
    def initialize(pts)
      @vertices = pts.map { |p| Vertex.new(p) }
      @edges = @vertices.each_with_index.map { |v, i| Edge.new(v, @vertices[(i + 1) % @vertices.size]) }
    end
    def normal
      p = @vertices.map(&:position)
      (p[1] - p[0]).cross(p[2] - p[0]).normalize
    end
    def plane
      n = normal
      p0 = @vertices[0].position
      [n.x, n.y, n.z, -(n.x * p0.x + n.y * p0.y + n.z * p0.z)]
    end
    def loops; [outer_loop]; end
    def outer_loop; Loop.new(@vertices, @edges); end
    def bounds; Geom::BoundingBox.new.add(@vertices.map(&:position)); end
    def classify_point(pt)
      bounds.contains?(pt) ? PointInside : PointOutside
    end
  end

  class Dimension < Drawingelement
    attr_accessor :text
  end

  class DimensionLinear < Dimension
    TEXT_OUTSIDE_START = 0
    TEXT_CENTERED = 1
    TEXT_OUTSIDE_END = 2
    ALIGNED_TEXT_ABOVE = 0
    attr_accessor :text_position, :aligned_text_position
    attr_reader :p1, :p2, :off
    def initialize(p1, p2, off) @p1 = p1; @p2 = p2; @off = off end
    def has_aligned_text?; false; end
    def bounds; Geom::BoundingBox.new.add(@p1, @p2); end
  end

  class SectionPlane < Drawingelement
    def initialize(pl) @plane = pl end
    def get_plane; @plane; end
    def active?; true; end
    def bounds; Geom::BoundingBox.new; end
  end

  class Color
    def initialize(*a) @a = a end
  end

  class ArcCurve; end

  class Entities
    include Enumerable
    attr_reader :parent
    def initialize(parent) @parent = parent; @items = []; @observers = [] end
    def each(&b) @items.dup.each(&b) end
    def to_a; @items.dup; end
    def length; @items.size; end
    alias size length
    def [](i) @items[i] end
    def add_observer(o) @observers << o; true end
    def notify(m, *a) @observers.each { |o| o.send(m, self, *a) if o.respond_to?(m) } end
    def insert(e)
      e.parent_entities = self
      @items << e
      notify(:onElementAdded, e)
      e
    end
    def add_face(*pts) insert(Face.new(pts.flatten)) end
    def add_dimension_linear(p1, p2, off) insert(DimensionLinear.new(p1, p2, off)) end
    def add_group
      d = ComponentDefinition.new("Group##{$pid + 1}", true)
      Sketchup.active_model.definitions.add_def(d)
      insert(Group.new(d))
    end
    def add_instance(d, t) insert(ComponentInstance.new(d, t)) end
    def erase_entities(arr)
      [arr].flatten.each do |e|
        next unless @items.delete(e)
        e.erased!
        e.definition.instances.delete(e) if e.respond_to?(:definition)
        notify(:onElementRemoved, e.persistent_id)
      end
      nil
    end
    def modified(e) notify(:onElementModified, e) end
    # move an entity out of this collection without erasing it (keeps persistent id)
    def detach(e)
      return unless @items.delete(e)
      notify(:onElementRemoved, e.persistent_id)
      e
    end
  end

  class ComponentDefinition < Entity
    attr_accessor :name
    attr_reader :entities, :instances
    def initialize(name, group = false) @name = name; @group = group; @entities = Entities.new(self); @instances = [] end
    def group?; @group; end
    def image?; false; end
    def count_instances; @instances.size; end
    def bounds
      bb = Geom::BoundingBox.new
      @entities.to_a.each { |e| bb.add(e.bounds) if e.respond_to?(:bounds) && !e.is_a?(Dimension) }
      bb
    end
  end

  class ComponentInstance < Drawingelement
    attr_reader :definition, :transformation
    attr_accessor :name
    def initialize(d, t = Geom::Transformation.new) @definition = d; @transformation = t; @name = ''; d.instances << self end
    def entities; @definition.entities; end
    def transformation=(t) @transformation = t; parent_entities.modified(self) end
    def transform!(t) self.transformation = t * @transformation end
    def bounds
      bb = Geom::BoundingBox.new
      db = @definition.bounds
      return bb if db.empty?
      (0..7).each { |i| bb.add(@transformation * db.corner(i)) }
      bb
    end
    def explode; parent_entities.erase_entities([self]); [] end
  end

  class Group < ComponentInstance
    def initialize(d) super(d) end
  end

  class Layer < Entity
    attr_accessor :name, :folder
    attr_writer :visible
    def initialize(n) @name = n; @visible = true end
    def visible?; @visible; end
  end

  class LayerFolder < Entity
    attr_accessor :name, :folder
    attr_writer :visible
    def initialize(n) @name = n; @visible = true end
    def visible?; @visible; end
    def set_attribute(*) $stats[:folder_attribute_writes] += 1; super end
  end

  class Layers
    include Enumerable
    def initialize; @l = [Layer.new('Layer0')]; @f = []; end
    def each(&b) @l.each(&b) end
    def [](n) n.is_a?(Integer) ? @l[n] : @l.find { |x| x.name == n } end
    def add(n) self[n] || (@l << Layer.new(n)).last end
    def folders; @f.dup; end
    def add_folder(n) (@f << LayerFolder.new(n)).last end
    def add_observer(_o) true end
  end

  class Definitions
    include Enumerable
    def initialize; @d = []; @obs = []; end
    def each(&b) @d.each(&b) end
    def add_def(d) @d << d; @obs.each { |o| o.onComponentAdded(self, d) }; d end
    def add(n) add_def(ComponentDefinition.new(n)) end
    def add_observer(o) @obs << o; true end
  end

  class Page < Entity
    attr_accessor :name
    def initialize(n) @name = n; @vis = {} end
    def use_hidden_layers?; true; end
    def use_hidden_layers=(_v) end
    def set_visibility(l, v) @vis[l] = v end
  end

  class Pages
    include Enumerable
    attr_accessor :selected_page
    def initialize; @p = []; end
    def add(n) (@p << Page.new(n)).last end
    def each(&b) @p.each(&b) end
    def to_a; @p.dup; end
  end

  class Selection
    include Enumerable
    def initialize; @s = []; end
    def each(&b) @s.each(&b) end
    def to_a; @s.dup; end
    def add(*e) @s.concat(e.flatten) end
    def clear; @s.clear; end
    def length; @s.size; end
    alias size length
    def [](i) @s[i] end
    def empty?; @s.empty?; end
  end

  class Camera
    attr_accessor :eye, :target, :up
    def initialize
      @eye = Geom::Point3d.new(-100, -100, 100)
      @target = Geom::Point3d.new(0, 0, 0)
      @up = Geom::Vector3d.new(0, 0, 1)
    end
    def perspective?; true; end
    def fov; 35.0; end
    def height; 100.0; end
    def direction; (@target - @eye).normalize; end
    def xaxis; Geom::Vector3d.new(1, 0, 0); end
    def yaxis; Geom::Vector3d.new(0, 0, 1); end
  end

  # Front-view style projection: screen x -> model X, screen y -> model Z (1 px = 1 mm)
  class View
    attr_accessor :drawing_color, :line_width, :line_stipple
    def camera; @camera ||= Camera.new; end
    def model; Sketchup.active_model; end
    def invalidate; end
    def pixels_to_model(px, _p) px * 1.mm end
    def screen_coords(p) Geom::Point3d.new(p.x / 1.mm, p.z / 1.mm, 0) end
    def pickray(x, y) [Geom::Point3d.new(x.mm, -5000.mm, y.mm), Geom::Vector3d.new(0, 1, 0)] end
    def draw_lines(*) end
    def draw_points(*) end
    def draw_text(*) end
    def tooltip=(_t) end
  end

  class Tools
    attr_reader :active_tool_name
    def initialize; @active_tool_name = 'SelectionTool'; @obs = []; end
    def add_observer(o) @obs << o; true end
    # simulate the user picking a tool, then the tool changing state
    def use(name, state = 0)
      @active_tool_name = name
      @obs.each { |o| o.onActiveToolChanged(self, name, 0, state) }
    end
    def state(st) @obs.each { |o| o.onToolStateChanged(self, @active_tool_name, 0, st) } end
  end

  class InputPoint
    attr_reader :position
    def initialize(p = nil) @position = p end
    # front view: screen x -> X, screen y -> Z, on the plane y = $pick_y
    def pick(_v, x, y, _ref = nil) @position = Geom::Point3d.new(x.mm, ($pick_y || 0).mm, y.mm) end
    def valid?; !@position.nil?; end
    def degrees_of_freedom; 2; end
    def vertex; nil; end
    def edge; nil; end
    def face; nil; end
    def instance_path; $pick_path || []; end
    def draw(_v) end
  end

  class Model
    attr_reader :entities, :definitions, :layers, :pages, :selection, :tools
    attr_accessor :active_path
    def initialize
      @entities = Entities.new(self)
      @definitions = Definitions.new
      @layers = Layers.new
      @pages = Pages.new
      @selection = Selection.new
      @tools = Tools.new
      @observers = []
      @attrs = {}
    end
    def observers; @observers; end
    def active_entities; @entities; end
    def close_active; end
    def edit_transform; Geom::Transformation.new; end
    def get_attribute(d, k, default = nil) (@attrs[d] || {}).fetch(k, default) end
    def set_attribute(d, k, v) (@attrs[d] ||= {})[k] = v end
    def add_observer(o) @observers << o; true end
    def notify(m) @observers.each { |o| o.send(m, self) if o.respond_to?(m) } end
    def start_operation(*_a) $stats[:operations] += 1; notify(:onTransactionStart) end
    def commit_operation; notify(:onTransactionCommit) end
    def abort_operation; notify(:onTransactionAbort) end
    def raytrace(*_a) nil end
    def overlays; $stats[:overlays_used] += 1; nil end
    def active_view; @view ||= View.new; end
    def select_tool(_t) end
    def all_entities
      out = []
      walk = lambda do |ents|
        ents.to_a.each do |e|
          out << e
          if e.is_a?(Face)
            out.concat(e.vertices)
            out.concat(e.edges)
          end
        end
      end
      walk.call(@entities)
      @definitions.each { |d| walk.call(d.entities) }
      out
    end
    def find_entity_by_persistent_id(*ids)
      single = ids.size == 1 && !ids[0].is_a?(Array)
      ids = ids.flatten
      $stats[:pid_scans] += 1
      all = all_entities
      res = ids.map { |id| all.find { |e| e.persistent_id == id } }
      single ? res[0] : res
    end
    # a complete user operation (e.g. one Move)
    def user_op
      start_operation('user')
      yield
      commit_operation
    end
  end

  class EntitiesObserver; end
  class DefinitionsObserver; end
  class LayersObserver; end
  class ModelObserver; end
  class AppObserver; end
  class ToolsObserver; end
end

Sketchup.active_model = Sketchup::Model.new

# Box group from origin + size in mm; returns the instance.
def make_box(ents, o, s, name = 'Box')
  d = Sketchup.active_model.definitions.add(name)
  x, y, z = s.map(&:mm)
  pt = ->(a, b, c) { Geom::Point3d.new(a, b, c) }
  e = d.entities
  e.add_face(pt[0, 0, 0], pt[x, 0, 0], pt[x, y, 0], pt[0, y, 0])
  e.add_face(pt[0, 0, z], pt[0, y, z], pt[x, y, z], pt[x, 0, z])
  e.add_face(pt[0, 0, 0], pt[0, 0, z], pt[x, 0, z], pt[x, 0, 0])
  e.add_face(pt[0, y, 0], pt[x, y, 0], pt[x, y, z], pt[0, y, z])
  e.add_face(pt[0, 0, 0], pt[0, y, 0], pt[0, y, z], pt[0, 0, z])
  e.add_face(pt[x, 0, 0], pt[x, 0, z], pt[x, y, z], pt[x, y, 0])
  ents.add_instance(d, Geom::Transformation.translation(Geom::Vector3d.new(*o.map(&:mm))))
end

# Simulate "Make Group" on root instances: they move into a new group whose
# origin is `origin_mm`, keeping their persistent ids and world positions.
def make_group_of(insts, origin_mm, name = 'Nhom moi')
  model = Sketchup.active_model
  d = model.definitions.add_def(Sketchup::ComponentDefinition.new(name, true))
  t = Geom::Transformation.translation(Geom::Vector3d.new(*origin_mm.map(&:mm)))
  g = Sketchup::Group.new(d)
  model.start_operation('Make Group')
  insts.each do |i|
    i.parent_entities.detach(i)
    i.instance_variable_set(:@transformation, t.inverse * i.transformation)
    d.entities.insert(i)
  end
  model.entities.insert(g)
  g.instance_variable_set(:@transformation, t)
  model.commit_operation
  g
end
