program main
  implicit none
  integer :: H, W, i, j, ios, total
  character(len=2048) :: buf
  character(len=2048), allocatable :: lines(:)
  logical, allocatable :: solid(:,:)
  integer(1), allocatable :: st0(:,:,:), st1(:,:,:), st2(:,:,:), res(:,:,:)
  integer, parameter :: dr(4) = (/-1, 1, 0, 0/)
  integer, parameter :: dc(4) = (/0, 0, -1, 1/)
  logical :: ok
  character :: ch
  integer(8) :: a1, a2

  allocate(lines(5000))
  H = 0
  do
    read(*,'(A)',iostat=ios) buf
    if (ios /= 0) exit
    if (len_trim(buf) == 0) cycle
    H = H + 1
    lines(H) = buf
  end do
  W = len_trim(lines(1))
  allocate(solid(H,W), st0(H,W,2))
  st0 = 0
  st0(:,W,1) = 2
  st0(H,:,2) = 2
  total = 0
  do i = 1, H
    do j = 1, W
      ch = lines(i)(j:j)
      if (ch == '#') then
        solid(i,j) = .false.
        call setE(st0,i,j,1,2_1); call setE(st0,i,j,2,2_1)
        call setE(st0,i,j,3,2_1); call setE(st0,i,j,4,2_1)
      else
        solid(i,j) = .true.
        total = total + 1
        if (ch /= '.') then
          call setE(st0,i,j,1,merge(1_1,2_1,ch=='|'.or.ch=='L'.or.ch=='J'))
          call setE(st0,i,j,2,merge(1_1,2_1,ch=='|'.or.ch=='F'.or.ch=='7'))
          call setE(st0,i,j,3,merge(1_1,2_1,ch=='-'.or.ch=='7'.or.ch=='J'))
          call setE(st0,i,j,4,merge(1_1,2_1,ch=='-'.or.ch=='F'.or.ch=='L'))
        end if
      end if
    end do
  end do

  allocate(st1(H,W,2), st2(H,W,2))
  st1 = st0
  ok = propagate(st1, .false.)
  a1 = sumcalc(st1)

  st2 = st0
  a2 = 0
  if (solve(st2)) a2 = sumcalc(res)
  write(*,'(I0)') a1
  write(*,'(I0)') a2

contains

  subroutine setE(st, r, c, d, v)
    integer(1), intent(inout) :: st(:,:,:)
    integer, intent(in) :: r, c, d
    integer(1), intent(in) :: v
    integer :: rr, cc, k
    call idx(r, c, d, rr, cc, k)
    if (rr < 1 .or. cc < 1) return
    st(rr,cc,k) = v
  end subroutine

  subroutine idx(r, c, d, rr, cc, k)
    integer, intent(in) :: r, c, d
    integer, intent(out) :: rr, cc, k
    select case (d)
    case (1); rr = r-1; cc = c; k = 2
    case (2); rr = r; cc = c; k = 2
    case (3); rr = r; cc = c-1; k = 1
    case default; rr = r; cc = c; k = 1
    end select
  end subroutine

  integer function getE(st, r, c, d)
    integer(1), intent(in) :: st(:,:,:)
    integer, intent(in) :: r, c, d
    integer :: rr, cc, k
    call idx(r, c, d, rr, cc, k)
    if (rr < 1 .or. cc < 1) then
      getE = 2
    else
      getE = st(rr,cc,k)
    end if
  end function

  integer(8) function sumcalc(st)
    integer(1), intent(in) :: st(:,:,:)
    integer :: r, c, v
    logical :: u, d, l, rt
    sumcalc = 0
    do r = 1, H
      do c = 1, W
        if (.not. solid(r,c)) cycle
        u = getE(st,r,c,1) == 1
        d = getE(st,r,c,2) == 1
        l = getE(st,r,c,3) == 1
        rt = getE(st,r,c,4) == 1
        if (count((/u,d,l,rt/)) /= 2) cycle
        v = 0
        if (u .and. d) v = 2
        if (l .and. rt) v = 3
        if (d .and. rt) v = 5
        if (d .and. l) v = 7
        if (u .and. rt) v = 11
        if (u .and. l) v = 13
        sumcalc = sumcalc + int(v,8) * int(1 + (r-1) + 1000*(c-1), 8)
      end do
    end do
  end function

  logical function propagate(st, useLoop)
    integer(1), intent(inout) :: st(:,:,:)
    logical, intent(in) :: useLoop
    logical :: changed, ok2
    integer :: r, c, d, y, u, g
    propagate = .true.
    do
      changed = .false.
      do r = 1, H
        do c = 1, W
          if (.not. solid(r,c)) cycle
          y = 0; u = 0
          do d = 1, 4
            g = getE(st,r,c,d)
            if (g == 1) y = y + 1
            if (g == 0) u = u + 1
          end do
          if (y > 2 .or. y + u < 2) then
            propagate = .false.
            return
          end if
          if (u > 0) then
            if (y == 2) then
              do d = 1, 4
                if (getE(st,r,c,d) == 0) call setE(st,r,c,d,2_1)
              end do
              changed = .true.
            else if (y + u == 2) then
              do d = 1, 4
                if (getE(st,r,c,d) == 0) call setE(st,r,c,d,1_1)
              end do
              changed = .true.
            end if
          end if
        end do
      end do
      if (.not. changed .and. useLoop) then
        call loopcheck(st, changed, ok2)
        if (.not. ok2) then
          propagate = .false.
          return
        end if
      end if
      if (.not. changed) exit
    end do
  end function

  subroutine loopcheck(st, changed, ok2)
    integer(1), intent(inout) :: st(:,:,:)
    logical, intent(inout) :: changed
    logical, intent(out) :: ok2
    integer, allocatable :: comp(:,:), q(:), csize(:)
    integer :: r, c, nc, qh, qt, cur, cr, cc2, d, nr, ncc, sz, b
    logical :: hasEnd
    allocate(comp(H,W), q(H*W), csize(H*W))
    comp = 0
    nc = 0
    ok2 = .true.
    do r = 1, H
      do c = 1, W
        if (.not. solid(r,c) .or. comp(r,c) /= 0) cycle
        nc = nc + 1
        comp(r,c) = nc
        qh = 1; qt = 1
        q(1) = (r-1)*W + c
        sz = 0
        hasEnd = .false.
        do while (qh <= qt)
          cur = q(qh); qh = qh + 1
          cr = (cur-1)/W + 1
          cc2 = mod(cur-1, W) + 1
          sz = sz + 1
          b = 0
          do d = 1, 4
            if (getE(st,cr,cc2,d) == 1) then
              b = b + 1
              nr = cr + dr(d); ncc = cc2 + dc(d)
              if (comp(nr,ncc) == 0) then
                comp(nr,ncc) = nc
                qt = qt + 1
                q(qt) = (nr-1)*W + ncc
              end if
            end if
          end do
          if (b < 2) hasEnd = .true.
        end do
        csize(nc) = sz
        if (.not. hasEnd .and. sz < total) then
          ok2 = .false.
          return
        end if
      end do
    end do
    do r = 1, H
      do c = 1, W
        if (.not. solid(r,c)) cycle
        do d = 2, 4, 2
          if (getE(st,r,c,d) == 0) then
            nr = r + dr(d); ncc = c + dc(d)
            if (comp(r,c) == comp(nr,ncc) .and. csize(comp(r,c)) < total) then
              call setE(st,r,c,d,2_1)
              changed = .true.
            end if
          end if
        end do
      end do
    end do
  end subroutine

  recursive logical function solve(st) result(rv)
    integer(1), intent(inout) :: st(:,:,:)
    integer(1), allocatable :: b(:,:,:)
    integer :: r, c, k, fr, fc, fk
    rv = .false.
    if (.not. propagate(st, .true.)) return
    fr = 0; fc = 0; fk = 0
    outer: do r = 1, H
      do c = 1, W
        do k = 1, 2
          if (st(r,c,k) == 0) then
            fr = r; fc = c; fk = k
            exit outer
          end if
        end do
      end do
    end do outer
    if (fr == 0) then
      res = st
      rv = .true.
      return
    end if
    allocate(b(H,W,2))
    b = st
    b(fr,fc,fk) = 1
    if (solve(b)) then
      rv = .true.
      return
    end if
    b = st
    b(fr,fc,fk) = 2
    rv = solve(b)
  end function

end program main
