# frozen_string_literal: true

RSpec.describe Lrama::Reporter::Graph do
  let(:grammar_text) do
    <<~INPUT
      %{
      // Prologue
      %}

      %token NUM

      %%

      list : /* empty */
           | list expr
           ;

      expr : NUM
           | expr '+' expr
           ;

      %%
    INPUT
  end

  let(:states) do
    grammar = Lrama::Parser.new(grammar_text, "graph.y").parse
    grammar.prepare
    grammar.validate!
    s = Lrama::States.new(grammar, Lrama::Tracer.new(Lrama::Logger.new))
    s.compute
    s
  end

  describe "#report" do
    it "writes a DOT digraph header" do
      io = StringIO.new
      described_class.new.report(io, states)

      expect(io.string).to start_with("digraph")
      expect(io.string).to include("{")
      expect(io.string).to end_with("}\n")
    end

    it "emits a node for every state" do
      io = StringIO.new
      described_class.new.report(io, states)

      states.states.each do |state|
        expect(io.string).to match(/^\s*#{state.id}\s+\[/)
      end
    end

    it "emits state items inside node labels" do
      io = StringIO.new
      described_class.new.report(io, states)

      expect(io.string).to include("State 0")
      expect(io.string).to include("$accept")
    end

    it "emits a solid edge labeled with the terminal name for shifts" do
      io = StringIO.new
      described_class.new.report(io, states)

      shift_edges = io.string.lines.grep(/->.*style=solid/)
      expect(shift_edges).not_to be_empty
      expect(io.string).to include('"NUM"')
    end

    it "emits a dashed edge labeled with the non-terminal name for gotos" do
      io = StringIO.new
      described_class.new.report(io, states)

      goto_edges = io.string.lines.grep(/->.*style=dashed/)
      expect(goto_edges).not_to be_empty
      expect(io.string).to include('"expr"').or include('"list"')
    end

    it "emits diamond reduce action nodes labelled with rule number" do
      io = StringIO.new
      described_class.new.report(io, states)

      expect(io.string).to match(/shape=diamond/)
      expect(io.string).to match(/label="R\d+/)
    end

    it "emits an Accept node for the accept state" do
      io = StringIO.new
      described_class.new.report(io, states)

      expect(io.string).to include("Accept")
    end
  end
end
