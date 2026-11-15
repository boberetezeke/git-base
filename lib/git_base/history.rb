module GitBase
  class History
    attr_reader :entries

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
  end
end
