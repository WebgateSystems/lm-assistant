class AppIdService
  class << self
    def version
      @version ||= check_hash
    end

    private

    def check_hash
      if File.exist?('REVISION')
        File.read('REVISION').first(8)
      else
        git_hash
      end
    end

    def git_hash
      `git rev-parse --short HEAD`.chomp
    end
  end
end
