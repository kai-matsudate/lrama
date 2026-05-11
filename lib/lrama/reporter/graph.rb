# rbs_inline: enabled
# frozen_string_literal: true

module Lrama
  class Reporter
    # Emits the parser automaton as a Graphviz DOT graph.
    #
    # Each LR state becomes a box node containing its item set. Shifts on
    # terminals are drawn as solid edges, gotos on non-terminals as dashed
    # edges, and reduce actions as diamond nodes attached to the state in
    # which the reduction is applied. The accept action is rendered as a
    # double-octagon "Accept" node.
    #
    # Render to SVG via: `dot -Tsvg <file>.gv -o <file>.svg`
    class Graph
      # @rbs (IO io, Lrama::States states) -> void
      def report(io, states)
        io << "digraph LR {\n"
        io << "  graph [rankdir=LR];\n"
        io << "  node  [fontname=\"Courier\", fontsize=10];\n"
        io << "  edge  [fontname=\"Courier\", fontsize=9];\n"

        states.states.each do |state|
          write_state_node(io, state)
        end

        states.states.each do |state|
          write_shifts(io, state)
          write_gotos(io, state)
          write_reduces(io, state)
        end

        io << "}\n"
      end

      private

      # @rbs (IO io, Lrama::State state) -> void
      def write_state_node(io, state)
        label = String.new("State #{state.id}\\l")
        state.kernels.each do |item|
          label << escape(item.to_s) << "\\l"
        end
        io << %(  #{state.id} [label="#{label}", shape=box, style=filled, fillcolor=lightyellow];\n)
      end

      # @rbs (IO io, Lrama::State state) -> void
      def write_shifts(io, state)
        state.term_transitions.reject(&:not_selected).each do |shift|
          sym = escape(shift.next_sym.display_name)
          io << %(  #{state.id} -> #{shift.to_state.id} [label="#{sym}", style=solid];\n)
        end
      end

      # @rbs (IO io, Lrama::State state) -> void
      def write_gotos(io, state)
        state.nterm_transitions.each do |goto|
          sym = escape(goto.next_sym.id.s_value)
          io << %(  #{state.id} -> #{goto.to_state.id} [label="#{sym}", style=dashed, color=darkgreen];\n)
        end
      end

      # @rbs (IO io, Lrama::State state) -> void
      def write_reduces(io, state)
        rules_seen = {} #: Hash[Integer, bool]

        state.non_default_reduces.each do |reduce|
          rule = reduce.item.rule
          next if rules_seen[rule.id]
          rules_seen[rule.id] = true
          write_reduce_action(io, state, rule)
        end

        if (r = state.default_reduction_rule) && !rules_seen[r.id]
          if r.initial_rule?
            write_accept_action(io, state)
          else
            write_reduce_action(io, state, r)
          end
        end
      end

      # @rbs (IO io, Lrama::State state, Lrama::Grammar::Rule rule) -> void
      def write_reduce_action(io, state, rule)
        action_id = %("r_#{state.id}_#{rule.id}")
        label = "R#{rule.id}\\n#{escape(rule.lhs.display_name)}"
        io << %(  #{action_id} [label="#{label}", shape=diamond, style=filled, fillcolor=lightpink, fontsize=9];\n)
        io << %(  #{state.id} -> #{action_id} [color=red, arrowhead=none];\n)
      end

      # @rbs (IO io, Lrama::State state) -> void
      def write_accept_action(io, state)
        action_id = %("acc_#{state.id}")
        io << %(  #{action_id} [label="Accept", shape=doubleoctagon, style=filled, fillcolor=gold, fontsize=10];\n)
        io << %(  #{state.id} -> #{action_id} [color=blue, arrowhead=none];\n)
      end

      # @rbs (String s) -> String
      def escape(s)
        s.to_s.gsub('\\', '\\\\\\\\').gsub('"', '\\"')
      end
    end
  end
end
