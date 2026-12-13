module GitBase
  class ChangesSummary
    attr_reader :changes, :object_guid, :is_new_object

    def initialize(object_guid, is_new_object)
      @object_guid = object_guid
      @is_new_object = is_new_object
      @changes = {}
    end

    def add(change)
      @changes[change.name] = change
    end

    def ==(other)
      return false unless other.is_a?(ChangesSummary)
      return false unless @object_guid == other.object_guid
      return false unless @is_new_object == other.is_new_object
      comps = @changes.map do |k, change|
        other.changes[k] == change
      end
      comps.select{|c| c}.size == @changes.keys.size
    end

    def to_s
      "ChangesSummary(object_guid: #{@object_guid}, is_new_object: #{@is_new_object}, changes: #{@changes})"
    end
  end
end
