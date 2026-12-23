module GitBase
  class History
    def initialize(git_base, json)
      @git_base = git_base
      @json = json
      @entries = json.map do |j|
        changes_summaries = YAML::unsafe_load(j[:changes_summaries])
        changes_summaries.map do |changes_summary|
          HistoryEntry.new(git_base, j, changes_summary)
        end.reverse
      end.flatten
    end

    def entries(combined: false)
      if combined
        entries_by_id = {}
        @entries.each do |entry|
          if entries_by_id.has_key?(entry.changes_summary.object_guid)
            entries_by_id[entry.changes_summary.object_guid].push(entry)
          else
            entries_by_id[entry.changes_summary.object_guid] = [entry]
          end
        end
        entries_by_id.map do |_id, entry|
          combine_entries(entry)
        end
      else
        @entries
      end
    end

    def combine_entries(entries)
      combined_entry = entries.first
      cs = combined_entry.changes_summary
      entries[1..-1].each do |entry|
        cs.merge!(entry.changes_summary)
      end
      combined_entry.update_with_merged_changes_summary(cs)
      combined_entry
    end
  end
end
