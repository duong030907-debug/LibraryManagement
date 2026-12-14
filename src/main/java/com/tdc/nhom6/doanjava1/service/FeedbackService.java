package com.tdc.nhom6.doanjava1.service;

import com.tdc.nhom6.doanjava1.model.*;
import org.springframework.stereotype.Service;
import java.util.*;

@Service
public class FeedbackService {
    private final List<Feedback> items = new ArrayList<>();
    private long nextId = 1;

    public FeedbackService() {
        seed("Đề xuất bổ sung sách Java", "Thư viện nên bổ sung thêm giáo trình Java nâng cao.", false);
        seed("Cập nhật giờ mở cửa", "Mong thư viện thông báo giờ mở cửa cuối tuần rõ hơn.", false);
        seed("Khu vực đọc sách", "Đề nghị bổ sung ổ cắm điện tại bàn đọc.", false);
        seed("Lỗi tìm kiếm", "Một số từ khóa tìm sách chưa cho kết quả như mong đợi.", false);
        seed("Tài liệu học tập", "Mong có thêm tài liệu thực hành cấu trúc dữ liệu.", false);
        seed("Hướng dẫn mượn sách", "Đề nghị có hướng dẫn sử dụng mã lấy sách.", true);
        seed("Chất lượng phục vụ", "Nhân viên hướng dẫn nhiệt tình và dễ hiểu.", true);
        seed("Sắp xếp danh mục", "Danh mục sách mới dễ theo dõi hơn trước.", true);
    }

    private void seed(String title, String content, boolean resolved) {
        Feedback f = new Feedback(nextId++, title, content);
        if (resolved) f.setHandledBy("Quản trị viên thư viện");
        items.add(0, f);
    }

    public synchronized void send(Account account, String title, String content) {
        requireActive(account);
        title = title == null ? "" : title.strip();
        content = content == null ? "" : content.strip();
        if (title.isEmpty() || title.length() > 150)
            throw new IllegalArgumentException("Tiêu đề phải có từ 1 đến 150 ký tự.");
        if (content.isEmpty() || content.length() > 2000)
            throw new IllegalArgumentException("Nội dung phải có từ 1 đến 2000 ký tự.");
        items.add(0, new Feedback(nextId++, title, content));
    }

    public synchronized List<Feedback> findVisible(Account account) {
        requireActive(account);
        if (!account.canManage()) throw new IllegalArgumentException("Bạn không có quyền xem phản hồi.");
        return new ArrayList<>(items);
    }

    public synchronized void resolve(Account account, Long id) {
        requireActive(account);
        if (!account.canManage()) throw new IllegalArgumentException("Bạn không có quyền xử lý phản hồi.");
        Feedback f = items.stream().filter(x -> x.getId().equals(id)).findFirst()
            .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy phản hồi."));
        if (!f.isResolved()) f.setHandledBy(account.getFullName());
    }

    private void requireActive(Account account) {
        if (account == null || !account.isActive()) throw new IllegalArgumentException("Tài khoản không hợp lệ.");
    }
}
