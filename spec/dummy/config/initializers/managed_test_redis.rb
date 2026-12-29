if Rails.env.test? && ENV.key?("DB_CACHE_HOST")
  # Sidekiq 6 in the Rails appraisals supports :namespace. Newer clients
  # use redis-client middleware for the queue keys instead.
  module ManagedQueueKeys
    def call(command, config)
      prefix_queue_key(command)
      super
    end

    def call_pipelined(commands, config)
      commands.each { |command| prefix_queue_key(command) }
      super
    end

  private

    def prefix_queue_key(command)
      return unless %w[llen lindex lrange lpush rpush sadd smembers srem zadd zrange zrem].include?(command.first.downcase)

      command[1] = "#{ENV.fetch('DB_CACHE_DATABASE_PREFIX')}#{command.fetch(1)}"
    end
  end

  Sidekiq.configure_client do |config|
    options = {
      host: ENV.fetch("DB_CACHE_HOST"), port: Integer(ENV.fetch("DB_CACHE_PORT")),
      username: ENV.fetch("DB_CACHE_USERNAME"), password: ENV.fetch("DB_CACHE_PASSWORD"),
      db: Integer(ENV.fetch("DB_CACHE_DATABASE"))
    }
    if Sidekiq::VERSION.start_with?("6.")
      options[:namespace] = ENV.fetch("DB_CACHE_DATABASE_PREFIX").delete_suffix(":")
    else
      options[:middlewares] = [ManagedQueueKeys]
    end
    config.redis = options
  end
end
