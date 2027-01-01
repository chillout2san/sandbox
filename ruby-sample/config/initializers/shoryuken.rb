# キューが空の時は、メッセージが届くまで最大 20 秒待つ（ロングポーリング）
Shoryuken.sqs_client_receive_message_opts = { wait_time_seconds: 20 }
