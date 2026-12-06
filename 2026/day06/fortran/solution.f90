program main
  implicit none
  character(len=100000) :: line
  integer :: ios, i, n, p, q, id, other, maxid, ne, cap
  integer, allocatable :: ea(:), eb(:), tmp(:)
  integer, allocatable :: st(:), adj(:), pos(:), dA(:), dB(:), qu(:)
  logical, allocatable :: present(:)
  integer :: a, b, k, j, h, t, nd, dmax, cA, cB, nn
  integer :: lx(0:3), ly(0:3)
  integer :: px(3), py(3), lid(3)
  integer :: sw, sx, sy, tx, ty, ux, uy, ok, cx, cy, center
  integer(kind=8) :: r1, r2
  logical :: dup

  cap = 1024
  allocate(ea(cap), eb(cap))
  ne = 0
  maxid = 0
  do
    read(*,'(A)',iostat=ios) line
    if (ios /= 0) exit
    n = len_trim(line)
    if (n == 0) cycle
    p = index(line(1:n),'-')
    if (p == 0) cycle
    read(line(1:p-1),*) id
    maxid = max(maxid,id)
    q = p+1
    do while (q <= n)
      i = q
      do while (i <= n)
        if (line(i:i) == ',') exit
        i = i+1
      end do
      read(line(q:i-1),*) other
      maxid = max(maxid,other)
      call add(id,other)
      call add(other,id)
      q = i+1
    end do
  end do

  allocate(st(maxid+2), pos(maxid+2), present(maxid+1))
  allocate(adj(max(ne,1)), dA(0:maxid), dB(0:maxid), qu(maxid+1))
  present = .false.
  st = 0
  do i = 1, ne
    st(ea(i)+1) = st(ea(i)+1)+1
  end do
  ! st(v+1) = count of v ; prefix: start of v is st(v) after cumulative
  do i = 1, maxid+1
    st(i+1) = st(i+1)+st(i)
  end do
  ! start index of node v (0..maxid): st(v+1)... shift usage: start=st(v)+1
  pos = st
  do i = 1, ne
    pos(ea(i)) = pos(ea(i))+1
    adj(pos(ea(i))) = eb(i)
    present(ea(i)) = .true.
  end do
  ! node v adjacency: adj(st(v)+1 : st(v+1)) with st indexed v
  ! corner search
  cA = -1
  nn = 0
  do i = 1, maxid
    if (.not. present(i)) cycle
    nn = nn+1
  end do
  dB = -1
  do i = 1, maxid
    if (present(i) .and. corner(i)) then
      cA = i
      exit
    end if
  end do
  call bfs(cA, dA)
  dmax = 0
  do i = 1, maxid
    if (present(i)) dmax = max(dmax, dA(i))
  end do
  nd = dmax/2
  cB = -1
  do i = 1, maxid
    if (present(i) .and. dA(i) == nd .and. corner(i)) then
      cB = i
      exit
    end if
  end do
  call bfs(cB, dB)
  ! local coords: x=(dA-dB+nd)/2, y=dA-x
  center = -1
  do i = 1, maxid
    if (.not. present(i)) cycle
    if (dA(i) == nd .and. dB(i) == nd) center = i
  end do
  print '(I0)', center
  px = (/47,29,56/)
  py = (/30,59,35/)
  lid = (/1,2,3/)
  do k = 0, 7
    sw = k/4
    sx = 1-2*mod(k,2)
    sy = 1-2*mod(k/2,2)
    call tf(lid(1), sw, sx, sy, ux, uy)
    tx = px(1)-ux
    ty = py(1)-uy
    ok = 1
    do j = 2, 3
      call tf(lid(j), sw, sx, sy, ux, uy)
      if (ux+tx /= px(j) .or. uy+ty /= py(j)) ok = 0
    end do
    if (ok == 1) then
      call tf(2026, sw, sx, sy, ux, uy)
      r1 = ux+tx
      r2 = uy+ty
      print '(I0,A,I0)', r1, ',', r2
      exit
    end if
  end do

contains
  subroutine add(x, y)
    integer, intent(in) :: x, y
    if (ne == cap) then
      allocate(tmp(cap*2)); tmp(1:cap) = ea; call move_alloc(tmp, ea)
      allocate(tmp(cap*2)); tmp(1:cap) = eb; call move_alloc(tmp, eb)
      cap = cap*2
    end if
    ne = ne+1
    ea(ne) = x
    eb(ne) = y
  end subroutine

  logical function corner(v)
    integer, intent(in) :: v
    integer :: s, e, u, w, c
    s = st(v)+1
    e = st(v+1)
    c = 0
    do u = s, e
      dup = .false.
      do w = s, u-1
        if (adj(w) == adj(u)) dup = .true.
      end do
      if (.not. dup) c = c+1
    end do
    corner = (c == 2)
  end function

  subroutine bfs(src, d)
    integer, intent(in) :: src
    integer, intent(out) :: d(0:)
    integer :: hd, tl, v, u, w
    d = -1
    d(src) = 0
    hd = 1; tl = 1
    qu(1) = src
    do while (hd <= tl)
      v = qu(hd); hd = hd+1
      do u = st(v)+1, st(v+1)
        w = adj(u)
        if (d(w) < 0) then
          d(w) = d(v)+1
          tl = tl+1
          qu(tl) = w
        end if
      end do
    end do
  end subroutine

  subroutine tf(v, sw_, sx_, sy_, ox, oy)
    integer, intent(in) :: v, sw_, sx_, sy_
    integer, intent(out) :: ox, oy
    integer :: x, y, u, w
    x = (dA(v)-dB(v)+nd)/2
    y = dA(v)-x
    if (sw_ == 1) then
      u = y; w = x
    else
      u = x; w = y
    end if
    ox = sx_*u
    oy = sy_*w
  end subroutine
end program main
