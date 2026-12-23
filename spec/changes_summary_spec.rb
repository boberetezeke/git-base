require_relative "./spec_helper"
require_relative "../lib/git_base"

describe GitBase::ChangesSummary do
  it "creates a changes summary" do
    changes_summary = GitBase::ChangesSummary.new("object_guid", true)
    changes_summary.add(GitBase::Change.new(:field1, nil, "value1"))
    changes_summary.add(GitBase::Change.new(:field2, "old_value2", "new_value2"))

    expect(changes_summary.object_guid).to eq("object_guid")
    expect(changes_summary.is_new_object).to be_truthy
    expect(changes_summary.changes.size).to eq(2)
    expect(changes_summary.changes[:field1].old_value).to be_nil
    expect(changes_summary.changes[:field1].new_value).to eq("value1")
    expect(changes_summary.changes[:field2].old_value).to eq("old_value2")
    expect(changes_summary.changes[:field2].new_value).to eq("new_value2")
  end

  describe "#merge!" do
    let(:changes_summary1) do
      cs = GitBase::ChangesSummary.new("object_guid", true)
      cs.add(GitBase::Change.new(:field1, nil, "value1"))
      cs.add(GitBase::Change.new(:field2, "old_value2", "new_value2"))
      cs
    end
    let(:changes_summary2) do
      cs = GitBase::ChangesSummary.new("object_guid", false)
      cs.add(GitBase::Change.new(:field3, nil, "value3"))
      cs.add(GitBase::Change.new(:field4, "old_value4", "new_value4"))
      cs
    end
    let(:changes_summary_match) do
      cs = GitBase::ChangesSummary.new("object_guid", false)
      cs.add(GitBase::Change.new(:field1, "value1", "value5"))
      cs
    end
    let(:changes_summary_no_match) do
      cs = GitBase::ChangesSummary.new("object_guid", false)
      cs.add(GitBase::Change.new(:field1, "value2", "value5"))
      cs
    end

    it "merges two non-overlapping changes summaries" do
      changes_summary1.merge!(changes_summary2)

      expect(changes_summary1.object_guid).to eq("object_guid")
      expect(changes_summary1.is_new_object).to be_truthy
      expect(changes_summary1.changes.size).to eq(4)
      expect(changes_summary1.changes[:field1].old_value).to be_nil
      expect(changes_summary1.changes[:field1].new_value).to eq("value1")
      expect(changes_summary1.changes[:field2].old_value).to eq("old_value2")
      expect(changes_summary1.changes[:field2].new_value).to eq("new_value2")
      expect(changes_summary1.changes[:field3].old_value).to be_nil
      expect(changes_summary1.changes[:field3].new_value).to eq("value3")
      expect(changes_summary1.changes[:field4].old_value).to eq("old_value4")
      expect(changes_summary1.changes[:field4].new_value).to eq("new_value4")
    end

    it "merges two overlapping changes summaries, with the second summary overriding the first" do
      changes_summary1.merge!(changes_summary_match)

      expect(changes_summary1.object_guid).to eq("object_guid")
      expect(changes_summary1.is_new_object).to be_truthy
      expect(changes_summary1.changes.size).to eq(2)
      expect(changes_summary1.changes[:field1].old_value).to be_nil
      expect(changes_summary1.changes[:field1].new_value).to eq("value5")
      expect(changes_summary1.changes[:field2].old_value).to eq("old_value2")
      expect(changes_summary1.changes[:field2].new_value).to eq("new_value2")
    end

    it "when merging two changes raise an error if the new of old of the new doesnt match old of the new" do
      expect do
        changes_summary1.merge!(changes_summary_no_match)
      end.to raise_error(RuntimeError, /Cannot merge changes for field1/)
    end
  end
end