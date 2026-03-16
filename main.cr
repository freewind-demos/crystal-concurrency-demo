require "channel"

# ===== 1. 使用 spawn 和 Channel =====
puts "===== 1. 使用 spawn 和 Channel ====="

# 创建 Channel
channel = Channel(Int32).new

# 生产者
spawn do
  5.times do |i|
    channel.send(i * 10)
    puts "发送: #{i * 10}"
  end
  channel.close
end

# 消费者
spawn do
  while value = channel.receive?
    puts "接收: #{value}"
  end
end

# 等待完成
sleep Time::Span.new(seconds: 1)

# ===== 2. 多个 Channel (select) =====
puts "\n===== 2. 多个 Channel (select) ====="

channel1 = Channel(String).new
channel2 = Channel(String).new

# 两个生产者
spawn do
  ["Apple", "Banana", "Cherry"].each do |fruit|
    channel1.send(fruit)
  end
end

spawn do
  ["Red", "Green", "Blue"].each do |color|
    channel2.send(color)
  end
end

# 给生产者一点时间
sleep Time::Span.new(seconds: 0, nanoseconds: 100_000_000)

# 接收所有消息
3.times do
  select
  when value = channel1.receive?
    puts "Channel1: #{value}"
  when value = channel2.receive?
    puts "Channel2: #{value}"
  end
end

# ===== 3. 并行执行任务 =====
puts "\n===== 3. 并行执行任务 ====="

results = Channel(Int32).new

3.times do |i|
  spawn do
    sleep Time::Span.new(nanoseconds: rand(100_000_000..500_000_000))
    results.send(i * i)
  end
end

# 收集结果
sum = 0
3.times do
  sum += results.receive
end

puts "平方和: 0^2 + 1^2 + 2^2 = #{sum}"

# ===== 4. 并发累加器 =====
puts "\n===== 4. 并发累加器 ====="

counter = 0
mutex = Mutex.new

# 多个 Fiber 同时增加计数器
10.times do
  spawn do
    1000.times do
      mutex.lock
      counter += 1
      mutex.unlock
    end
  end
end

# 等待所有 Fiber 完成
sleep Time::Span.new(seconds: 1)

puts "计数器最终值: #{counter} (预期: 10000)"
