program main
  implicit none
  integer, parameter :: HS = 2097152, MAXN = 1000000
  integer, allocatable :: htab(:)
  character(len=32), allocatable :: names(:)
  integer, allocatable :: typ(:), ra(:), rb(:)
  integer(kind=8), allocatable :: dx(:), dy(:), px(:), py(:)
  logical, allocatable :: known(:), onst(:), valid(:)
  integer, allocatable :: st(:)
  integer :: n, ios, id, ntok
  character(len=512) :: line
  character(len=64) :: tok(6)
  integer(kind=8) :: a, b
  integer :: sid, xid

  allocate(htab(0:HS-1), names(MAXN), typ(MAXN), ra(MAXN), rb(MAXN))
  allocate(dx(MAXN), dy(MAXN), px(MAXN), py(MAXN), known(MAXN))
  allocate(st(MAXN+2), onst(MAXN), valid(MAXN))
  htab = 0
  n = 0
  typ = 0
  known = .false.
  onst = .false.
  valid = .false.
  px = 0
  py = 0
  do
    read(*,'(A)',iostat=ios) line
    if (ios /= 0) exit
    call tokenize(line, tok, ntok)
    if (ntok < 4) cycle
    id = getid(tok(1))
    if (tok(3) == 'at') then
      call parse2(tok(4), a, b)
      typ(id) = 1; dx(id) = a; dy(id) = b
    else if (tok(3) == 'between') then
      if (ntok < 6) cycle
      typ(id) = 3; ra(id) = getid(tok(4)); rb(id) = getid(tok(6))
    else
      if (ntok < 5) cycle
      call parse2(tok(3), a, b)
      typ(id) = 2; dx(id) = a; dy(id) = b; ra(id) = getid(tok(5))
    end if
  end do
  sid = getid('SHOVEL')
  xid = getid('X')
  call solve(sid)
  call solve(xid)
  write(*,'(I0,A,I0)') px(sid), ',', py(sid)
  write(*,'(I0,A,I0)') px(xid), ',', py(xid)

contains

  integer function getid(nm)
    character(len=*), intent(in) :: nm
    integer :: h, k
    h = 7
    do k = 1, len_trim(nm)
      h = mod(h*31 + ichar(nm(k:k)), HS)
    end do
    do
      if (htab(h) == 0) then
        n = n + 1
        names(n) = trim(nm)
        htab(h) = n
        getid = n
        return
      else if (names(htab(h)) == trim(nm)) then
        getid = htab(h)
        return
      end if
      h = mod(h+1, HS)
    end do
  end function

  subroutine tokenize(ln, t, nt)
    character(len=*), intent(in) :: ln
    character(len=64), intent(out) :: t(6)
    integer, intent(out) :: nt
    integer :: i, j, l
    nt = 0
    t = ' '
    l = len_trim(ln)
    i = 1
    do while (i <= l .and. nt < 6)
      if (ln(i:i) == ' ') then
        i = i + 1
      else
        j = i
        do while (j <= l)
          if (ln(j:j) == ' ') exit
          j = j + 1
        end do
        nt = nt + 1
        t(nt) = ln(i:j-1)
        i = j
      end if
    end do
  end subroutine

  subroutine parse2(s, a, b)
    character(len=*), intent(in) :: s
    integer(kind=8), intent(out) :: a, b
    character(len=64) :: c
    integer :: k
    c = s
    do k = 1, 64
      if (c(k:k) == ',') c(k:k) = ' '
    end do
    read(c,*) a, b
  end subroutine

  subroutine solve(t0)
    integer, intent(in) :: t0
    integer :: sp, t
    if (known(t0)) return
    sp = 1
    st(1) = t0
    onst(t0) = .true.
    do while (sp > 0)
      t = st(sp)
      if (known(t)) then
        onst(t) = .false.; sp = sp - 1
      else if (typ(t) == 0) then
        px(t) = 0; py(t) = 0; known(t) = .true.; valid(t) = .false.
        onst(t) = .false.; sp = sp - 1
      else if (typ(t) == 1) then
        px(t) = dx(t); py(t) = dy(t); known(t) = .true.; valid(t) = .true.
        onst(t) = .false.; sp = sp - 1
      else if (typ(t) == 2) then
        if (known(ra(t)) .or. onst(ra(t))) then
          if (known(ra(t))) then
            px(t) = px(ra(t)) + dx(t); py(t) = py(ra(t)) + dy(t)
            valid(t) = valid(ra(t))
          else
            px(t) = dx(t); py(t) = dy(t); valid(t) = .false.
          end if
          known(t) = .true.; onst(t) = .false.; sp = sp - 1
        else
          sp = sp + 1; st(sp) = ra(t); onst(ra(t)) = .true.
        end if
      else
        if (.not. known(ra(t)) .and. .not. onst(ra(t))) then
          sp = sp + 1; st(sp) = ra(t); onst(ra(t)) = .true.
        else if (.not. known(rb(t)) .and. .not. onst(rb(t))) then
          sp = sp + 1; st(sp) = rb(t); onst(rb(t)) = .true.
        else
          if (known(ra(t)) .and. known(rb(t))) then
            px(t) = (px(ra(t)) + px(rb(t))) / 2
            py(t) = (py(ra(t)) + py(rb(t))) / 2
            valid(t) = valid(ra(t)) .and. valid(rb(t))
          else
            px(t) = 0; py(t) = 0; valid(t) = .false.
          end if
          known(t) = .true.; onst(t) = .false.; sp = sp - 1
        end if
      end if
    end do
  end subroutine

end program main
