require 'time'

module GitBase
  class HistoryEntry
    # Git SHA for the commit containing this entry
    attr_reader :sha
    # The email address of the author as a String
    attr_reader :author
    # The commit message
    attr_reader :message
    # Time - the time of the change
    attr_reader :time
    # [Symbol, Change] - the symbol for the field that changed and the change description object
    attr_reader :changes_summary

    def initialize(git_base, json, changes_summary)
      @git_base = git_base
      @sha = json[:commit]
      @author = json[:author]
      @message = json[:message]
      @time = Time.parse(json[:date]).utc
      @changes_summary = changes_summary
    end

    def update_with_merged_changes_summary(merged_changes_summary)
      @changes_summary = merged_changes_summary
    end

    def retrieve
      @git_base.version_at(self)
    end

    def to_s
      "HistoryEntry(sha: #{@sha}, author: #{@author}, message: #{@message}, time: #{@time}, changes_summary: #{@changes_summary})"
    end
  end
end
