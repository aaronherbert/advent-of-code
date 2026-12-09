program main
  implicit none
  character(len=4096) :: line(3), seed
  character(len=256) :: out
  integer :: ios, i, k, slen, plen
  integer(kind=8) :: pstart, p1, p2
  character(len=64) :: tok
  do i = 1, 3
    read(*,'(A)',iostat=ios) line(i)
    line(i) = trim(adjustl(line(i)))
  end do
  seed = lastTok(line(1))
  slen = len_trim(seed)
  tok = lastTok(line(2))
  read(tok,*) pstart
  tok = lastTok(line(3))
  read(tok,*) plen
  out = ''
  do k = 0, plen-1
    out(k+1:k+1) = getch(pstart+k, int(slen,8))
  end do
  write(*,'(A)') trim(out)
  out = ''
  do k = 0, plen-1
    out(k+1:k+1) = getch(pstart+k+100000000000000_8, int(slen,8))
  end do
  write(*,'(A)') trim(out)
contains
  function lastTok(str) result(r)
    character(len=*), intent(in) :: str
    character(len=4096) :: r
    integer :: n, j
    n = len_trim(str)
    j = n
    do while (j >= 1)
      if (str(j:j) == ' ') exit
      j = j - 1
    end do
    r = str(j+1:n)
  end function
  function getch(p0, s) result(c)
    integer(kind=8), intent(in) :: p0, s
    character :: c
    integer(kind=8) :: p, n
    p = p0
    do while (p > s)
      n = int(sqrt(2.0d0*real(p-s,8)),8) - 2
      if (n < 0) n = 0
      do while (s + n*(n+1)/2 < p)
        n = n + 1
      end do
      p = 2*n - (p - (s + n*(n-1)/2))
    end do
    c = seed(p:p)
  end function
end program main
