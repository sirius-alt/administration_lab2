#include <iostream>
#include <unistd.h>
#include <sys/wait.h>
#include <cstdlib>
#include <chrono>
#include <thread>

int main(int argc, char* argv[]) {
    int duration = 10;
    int rate = 50;
    
    if (argc >= 2) duration = std::atoi(argv[1]);
    if (argc >= 3) rate = std::atoi(argv[2]);
    
    std::cout << "Генератор короткоживущих процессов запущен\n";
    std::cout << "Длительность: " << duration << " сек\n";
    std::cout << "Частота: ~" << rate << " процессов/сек\n";
    std::cout << "Всего будет создано: ~" << duration * rate << " процессов\n";
    
    auto start = std::chrono::steady_clock::now();
    long long created = 0;
    
    while (true) {
        auto now = std::chrono::steady_clock::now();
        auto elapsed = std::chrono::duration_cast<std::chrono::seconds>(now - start).count();
        if (elapsed >= duration) break;
        
        pid_t pid = fork();
        if (pid < 0) {
            std::cerr << "fork() failed\n";
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
            continue;
        }
        if (pid == 0) {
            usleep(10000 + (rand() % 40000));
            _exit(0);
        }
        created++;
        if (created % 100 == 0) {
            while (waitpid(-1, nullptr, WNOHANG) > 0) {}
        }
        usleep(1000000 / rate);
    }
    while (waitpid(-1, nullptr, 0) > 0) {}
    
    std::cout << "Создано процессов: " << created << "\n";
    return 0;
}
