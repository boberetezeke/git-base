require_relative "./spec_helper"
require_relative "../lib/git_base"

describe GitBase::History do
  describe '#combined' do
    let(:git_base) { double("GitBase") }
    let(:changes_summary_a1) do
      cs = GitBase::ChangesSummary.new("object_guid", true)
      cs.add(GitBase::Change.new(:x, nil, "value1"))
      cs.add(GitBase::Change.new(:y, "old_value2", "new_value2"))
      cs
    end
    let(:changes_summary_b) do
      cs = GitBase::ChangesSummary.new("object_guid_2", true)
      cs.add(GitBase::Change.new(:z, nil, "value3"))
      cs
    end
    let(:changes_summary_a2) do
      cs = GitBase::ChangesSummary.new("object_guid", false)
      cs.add(GitBase::Change.new(:x, "value1", "value1.1"))
      cs
    end
    let(:history_entry_a1) { double("HistoryEntry", object_guid: "object_guid", changes_summary: changes_summary_a1) }
    let(:history_entry_b) { double("HistoryEntry", object_guid: "object_guid_2", changes_summary: changes_summary_b) }
    let(:history_entry_a2) { double("HistoryEntry", object_guid: "object_guid", changes_summary: changes_summary_a2) }

    let(:history) { GitBase::History.new(git_base, []) }
    let(:entries) { [history_entry_a1, history_entry_b, history_entry_a2] }

    context 'with three entries, one of which is for the same object' do
      before do
        history.instance_variable_set(:@entries, entries)
      end

      it 'doesnt combine the entries when combined is false' do
        expect(history.entries(combined: false).size).to eq(3)
      end

      it 'combines the entries when combined is true' do
        expect(history.entries(combined: true).size).to eq(2)
      end
    end
  end
end