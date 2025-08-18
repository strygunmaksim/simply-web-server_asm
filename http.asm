format ELF64 executable

SYS_WRITE = 1
SYS_SOCK = 41
SYS_EXIT = 60
SYS_BIND = 49
SYS_CLOSE = 3
SYS_LISTEN = 50
SYS_ACCEPT = 43

STD_OUT = 1
STD_ERR = 2

EXIT_SUCCESS = 0
EXIT_FAILURE =  1

IPv4_C = 2
SOCK_STREAM = 1
INADDR_ANY = 0
CONN_MAX = 5

HTONS_6969 = 14619

macro print fd, buf, count
{
	mov rax, SYS_WRITE
	mov rdi, fd
	mov rsi, buf
	mov rdx, count
	syscall
}

macro socket domain, type, protocol
{
	mov rax, SYS_SOCK
	mov rdi, domain
	mov rsi, type
	mov rdx, protocol
	syscall
}

macro exit status 
{
	mov rax, SYS_EXIT
	mov rdi, status
	syscall
}

macro bind_sock fd_sock, addr, addr_len 
{
	mov rax, SYS_BIND
	mov rdi, fd_sock
	mov rsi, addr
	mov rdx, addr_len
	syscall
}

macro close_sock fd_sock
{
	mov rax, SYS_CLOSE
	mov rdi, fd_sock
	syscall
}

macro listen fd_sock, conn_max
{
	mov rax, SYS_LISTEN
	mov rdi, fd_sock
	mov rsi, conn_max
	syscall
}

macro accept fd_sock, addr, add_len
{
	mov rax, SYS_ACCEPT
	mov rdi, fd_sock
	mov rsi, addr
	mov rdx, add_len
	syscall
}

segment readable writeable
fd_sock dq 0
servaddr.sin_family dw 0
servaddr.sin_port   dw 0
servaddr.sin_addr   dd 0
servaddr.sin_zero   dq 0
sizeof_family = $ - servaddr.sin_family

cl_conn dq 0
clientaddr.sin_family dw 0
client_len dd sizeof_family

start_lisent db "Hello, Starting Simply Web Server!", 10
start_lisent_len = $ - start_lisent

bind_sock_msg db "Bind Sock!", 10
bind_sock_msg_len = $ - bind_sock_msg

listen_sock_msg db "Listen Sock", 10
listen_sock_msg_len = $ - listen_sock_msg

accept_sock_msg db "Accept Client", 10
accept_sock_msg_len = $ - accept_sock_msg

ok_msg db "OK!", 10
ok_mgs_len = $ - ok_msg

error_sock db "ERROR SOCK!", 10
error_sock_len = $ - error_sock

respone_plt db "HTTP/1.1 200 OK", 13, 10
            db "Content-Type: text/html; charset=utf-8", 13, 10
			;;db "Connection: close", 13, 10
			db 13,10
			db "<h1>HELLO NIkita!</h2>", 10
respone_plt_len = $ - respone_plt


segment readable executable
entry main
main:
	print STD_OUT, start_lisent, start_lisent_len

	socket IPv4_C, SOCK_STREAM, 0
	cmp rax, 0
	jl socket_error
	mov qword [fd_sock], rax    

	print STD_OUT, bind_sock_msg, bind_sock_msg_len
	mov word [servaddr.sin_family], IPv4_C
	mov word [servaddr.sin_port], HTONS_6969
	mov dword [servaddr.sin_addr], INADDR_ANY
	bind_sock [fd_sock], servaddr.sin_family, sizeof_family
	cmp rax, 0
	jl socket_error

	print STD_OUT, listen_sock_msg, listen_sock_msg_len
	listen [fd_sock], CONN_MAX
	cmp rax, 0
	jl socket_error

next_accept:
	print STD_OUT, accept_sock_msg, accept_sock_msg_len
	accept [fd_sock], clientaddr.sin_family, client_len
	cmp rax, 0
	jl socket_error

	mov qword [cl_conn], rax
	print [cl_conn], respone_plt, respone_plt_len
	close_sock [cl_conn]
	jmp next_accept

	print STD_OUT, ok_msg, ok_mgs_len
	
	close_sock [fd_sock]
	close_sock [cl_conn]

	exit EXIT_SUCCESS

socket_error:
	print STD_ERR, error_sock, error_sock_len
	close_sock [fd_sock]
	close_sock [cl_conn]
	exit EXIT_FAILURE


