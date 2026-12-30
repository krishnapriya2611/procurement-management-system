package com.procurement.system.config;

import com.procurement.system.entity.Product;
import com.procurement.system.entity.PurchaseOrder;
import com.procurement.system.entity.PurchaseRequisition;
import com.procurement.system.entity.Quotation;
import com.procurement.system.entity.RequisitionItem;
import com.procurement.system.entity.Supplier;
import com.procurement.system.repository.ProductRepository;
import com.procurement.system.repository.PurchaseOrderRepository;
import com.procurement.system.repository.PurchaseRequisitionRepository;
import com.procurement.system.repository.QuotationRepository;
import com.procurement.system.repository.SupplierRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Seeds 20 idempotent sample records for each of the 5 procurement divisions
 * (Suppliers, Products, Purchase Requisitions, Quotations, Purchase Orders).
 */
@Component
public class DataInitializer implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DataInitializer.class);

    private final SupplierRepository supplierRepository;
    private final ProductRepository productRepository;
    private final PurchaseRequisitionRepository requisitionRepository;
    private final QuotationRepository quotationRepository;
    private final PurchaseOrderRepository purchaseOrderRepository;

    public DataInitializer(
            SupplierRepository supplierRepository,
            ProductRepository productRepository,
            PurchaseRequisitionRepository requisitionRepository,
            QuotationRepository quotationRepository,
            PurchaseOrderRepository purchaseOrderRepository) {
        this.supplierRepository = supplierRepository;
        this.productRepository = productRepository;
        this.requisitionRepository = requisitionRepository;
        this.quotationRepository = quotationRepository;
        this.purchaseOrderRepository = purchaseOrderRepository;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (supplierRepository.count() > 0
                || productRepository.count() > 0
                || requisitionRepository.count() > 0
                || quotationRepository.count() > 0
                || purchaseOrderRepository.count() > 0) {
            log.info("DataInitializer skipped: database already initialized.");
            return;
        }

        List<Supplier> suppliers = seedSuppliers();
        List<Product> products = seedProducts();
        List<PurchaseRequisition> requisitions = seedRequisitions(products);
        seedQuotations(suppliers, requisitions);
        seedPurchaseOrders(suppliers, requisitions);

        log.info(
                "DataInitializer complete: suppliers={}, products={}, requisitions={}, quotations={}, purchaseOrders={}",
                supplierRepository.count(),
                productRepository.count(),
                requisitionRepository.count(),
                quotationRepository.count(),
                purchaseOrderRepository.count()
        );
    }

    private List<Supplier> seedSuppliers() {
        String[][] specs = {
            {"SUP-1001", "Tata Steel Downstream Products Ltd", "Sunil Deshmukh", "contact@tatasteel.com", "+91-22-66658282", "Bombay House, Homi Mody Street", "Mumbai", "Active"},
            {"SUP-1002", "Larsen & Toubro Electrical & Automation", "Pooja Iyer", "info@ltts.com", "+91-22-67525656", "L&T House, Ballard Estate", "Mumbai", "Active"},
            {"SUP-1003", "Bosch Rexroth Hydraulics India", "Karan Verma", "orders@boschrexroth.co.in", "+91-80-67571000", "Plot 96, Peenya Industrial Area", "Bengaluru", "Active"},
            {"SUP-1004", "SKF India Bearings & Seals", "Ramesh Nambiar", "sales@skfindia.com", "+91-20-66112500", "Chinchwad Industrial Zone", "Pune", "Active"},
            {"SUP-1005", "Bharat Heavy Electricals Ltd", "Rajan Pillai", "rajan@bhel.in", "+91-11-66337000", "BHEL House, Siri Fort", "New Delhi", "Active"},
            {"SUP-1006", "Siemens Industrial Automation India", "Ananya Kulkarni", "sales@siemens-ind.in", "+91-22-39677000", "Kalwa Works, Thane-Belapur Rd", "Thane", "Active"},
            {"SUP-1007", "ABB Power & Robotics Solutions", "Vikram Malhotra", "orders@abb-india.com", "+91-80-22949150", "Plot 5 & 6, Peenya Phase II", "Bengaluru", "Active"},
            {"SUP-1008", "Schneider Electric India Pvt Ltd", "Meera Krishnan", "support@schneider-ind.com", "+91-124-3894000", "DLF Cyber City, Phase III", "Gurugram", "Active"},
            {"SUP-1009", "Bharat Forge Precision Components", "Siddharth Patil", "rfq@bharatforge.com", "+91-20-67042500", "Mundhwa Industrial Estate", "Pune", "Active"},
            {"SUP-1010", "Kirloskar Pneumatic Systems Ltd", "Nikhil Joshi", "sales@kirloskarpneumatic.com", "+91-20-26727000", "Hadapsar Industrial Estate", "Pune", "Active"},
            {"SUP-1011", "Thermax Process Heating & Boilers", "Kavita Rao", "enquiries@thermaxglobal.com", "+91-20-66051200", "D-13, MIDC Chinchwad", "Pune", "Active"},
            {"SUP-1012", "Crompton Greaves Industrial Motors", "Arjun Menon", "motors@cgglobal.com", "+91-22-24237777", "CG House, Worli", "Mumbai", "Active"},
            {"SUP-1013", "Festo Pneumatic Automation India", "Divya Shetty", "orders@festo-india.com", "+91-80-22894100", "Bommasandra Industrial Area", "Bengaluru", "Active"},
            {"SUP-1014", "Parker Hannifin Fluid Connectors", "Rajesh Khanna", "sales@parker-india.com", "+91-22-65137081", "EL-26, TTC MIDC Mahape", "Navi Mumbai", "Active"},
            {"SUP-1015", "Timken Tapered Roller Bearings", "Suresh Babu", "contact@timken-india.com", "+91-80-41362000", "Electronic City Phase I", "Bengaluru", "Active"},
            {"SUP-1016", "JSW Steel Coated Products Ltd", "Neha Agarwal", "procurement@jsw.in", "+91-22-42861000", "JSW Centre, Bandra Kurla Complex", "Mumbai", "Active"},
            {"SUP-1017", "Hindalco Extrusions & Alloys", "Manoj Tiwari", "alloys@hindalco.com", "+91-22-66917000", "Ahura Centre, Andheri East", "Mumbai", "Active"},
            {"SUP-1018", "Cummins Industrial Powertrain", "Priya Nair", "parts@cummins-india.com", "+91-20-67067000", "Balewadi High Street", "Pune", "Inactive"},
            {"SUP-1019", "Honeywell Process Instrumentation", "Gaurav Bansal", "sensors@honeywell-ind.com", "+91-124-4975000", "Udyog Vihar Phase V", "Gurugram", "Active"},
            {"SUP-1020", "Emerson Valve & Actuator Controls", "Shalini Kapoor", "valves@emerson-ind.com", "+91-44-66214000", "Mahindra World City", "Chennai", "Inactive"}
        };

        List<Supplier> result = new ArrayList<>(specs.length);
        for (String[] s : specs) {
            Supplier entity = supplierRepository.findBySupplierCode(s[0])
                    .orElseGet(() -> supplierRepository.save(
                            new Supplier(s[0], s[1], s[2], s[3], s[4], s[5], s[6], s[7])
                    ));
            result.add(entity);
        }
        return result;
    }

    private List<Product> seedProducts() {
        Object[][] specs = {
            {"PRD-RAW-001", "Structural Steel Angles 50x50x5mm", "High tensile structural grade mild steel angle", "TON", new BigDecimal("54500.00"), true},
            {"PRD-HYD-002", "Proportional Flow Control Valve 24V", "Electro-hydraulic proportional directional valve", "PCS", new BigDecimal("18250.00"), true},
            {"PRD-ELC-003", "PLC Digital Output Module 16-Channel", "24V DC transistor output module for industrial PLC", "PCS", new BigDecimal("9400.00"), true},
            {"PRD-MEC-004", "Deep Groove Ball Bearing 6208-2RS", "Double sealed chrome steel precision bearing", "PCS", new BigDecimal("680.00"), true},
            {"PRD-MEC-005", "Nitrile Rubber O-Ring Kit (Metric)", "Standard hardness 70 Shore A assortment kit", "SET", new BigDecimal("1250.00"), true},
            {"PRD-ELC-006", "VFD AC Motor Drive 7.5 kW 415V", "Three-phase variable frequency inverter drive", "PCS", new BigDecimal("26800.00"), true},
            {"PRD-HYD-007", "High-Pressure Hydraulic Hose 3/4 in", "SAE 100R2AT double wire braided hose assembly", "MTR", new BigDecimal("890.00"), true},
            {"PRD-MEC-008", "Helical Inline Gearbox 15:1 Ratio", "Cast iron housing industrial speed reducer", "PCS", new BigDecimal("34200.00"), true},
            {"PRD-ELC-009", "Inductive Proximity Sensor M18 PNP", "Flush mount 8mm sensing distance 24V DC", "PCS", new BigDecimal("1450.00"), true},
            {"PRD-RAW-010", "Cold Rolled Steel Sheet 2mm CRCA", "IS 513 grade cold rolled annealed steel sheet", "TON", new BigDecimal("62400.00"), true},
            {"PRD-RAW-011", "Aluminum 6061-T6 Extruded Bar 40mm", "Precision machined structural alloy round bar", "KG", new BigDecimal("420.00"), true},
            {"PRD-PNE-012", "Double Acting Pneumatic Cylinder 63x150", "ISO 15552 magnetic piston air cylinder", "PCS", new BigDecimal("4850.00"), true},
            {"PRD-PNE-013", "FRL Air Preparation Unit 1/2 BSP", "Filter regulator lubricator with pressure gauge", "SET", new BigDecimal("3600.00"), true},
            {"PRD-ELC-014", "Industrial Ethernet Managed Switch 8P", "DIN rail 8-port 10/100/1000Base-T switch", "PCS", new BigDecimal("15900.00"), true},
            {"PRD-MEC-015", "Tapered Roller Bearing 30208", "Heavy radial and axial load industrial bearing", "PCS", new BigDecimal("1120.00"), true},
            {"PRD-HYD-016", "Hydraulic Gear Pump 22 cc/rev", "High efficiency aluminum body fixed displacement pump", "PCS", new BigDecimal("14750.00"), true},
            {"PRD-INS-017", "Digital Pressure Transmitter 0-250 Bar", "4-20mA two-wire stainless steel transducer", "PCS", new BigDecimal("7300.00"), true},
            {"PRD-ELC-018", "3-Phase Induction Motor 10 HP IE3", "Foot mounted TEFC squirrel cage electric motor", "PCS", new BigDecimal("31500.00"), true},
            {"PRD-SAF-019", "Safety Light Curtain 600mm Type 4", "24V DC optical machine guarding curtain pair", "SET", new BigDecimal("28400.00"), true},
            {"PRD-MEC-020", "Legacy Cast Iron Coupling 120mm", "Discontinued rigid flange shaft coupling", "PCS", new BigDecimal("2100.00"), false}
        };

        List<Product> result = new ArrayList<>(specs.length);
        for (Object[] p : specs) {
            String sku = (String) p[0];
            Product entity = productRepository.findBySku(sku)
                    .orElseGet(() -> productRepository.save(
                            new Product(
                                    sku,
                                    (String) p[1],
                                    (String) p[2],
                                    (String) p[3],
                                    (BigDecimal) p[4],
                                    (Boolean) p[5]
                            )
                    ));
            result.add(entity);
        }
        return result;
    }

    private List<PurchaseRequisition> seedRequisitions(List<Product> products) {
        String[] departments = {
            "Production & Press Shop",
            "Electrical & Automation",
            "Mechanical Maintenance",
            "Hydraulics & Utilities",
            "Quality & Safety"
        };
        String[] requesters = {
            "Amitabh Roy",
            "Deepak Joshi",
            "Suresh Nair",
            "Anjali Sharma",
            "Rohan Kulkarni"
        };

        List<PurchaseRequisition> result = new ArrayList<>(20);
        LocalDate baseDate = LocalDate.of(2026, 11, 1);

        for (int i = 1; i <= 20; i++) {
            String reqNo = String.format("REQ-2026-%03d", i);
            final int index = i;
            PurchaseRequisition entity = requisitionRepository.findByRequestNumber(reqNo)
                    .orElseGet(() -> {
                        LocalDate reqDate = baseDate.plusDays(index);
                        LocalDate requiredDate = reqDate.plusDays(14);
                        String status = (index <= 12) ? "Open" : (index <= 17 ? "Approved" : "Closed");
                        String dept = departments[(index - 1) % departments.length];
                        String requester = requesters[(index - 1) % requesters.length];
                        String remarks = "Scheduled procurement batch #" + index + " for " + dept;

                        PurchaseRequisition req = new PurchaseRequisition(
                                reqNo, reqDate, dept, requester, requiredDate, status, remarks
                        );

                        Product p1 = products.get((index - 1) % products.size());
                        Product p2 = products.get((index + 3) % products.size());
                        req.addItem(new RequisitionItem(
                                p1.getProductId(),
                                p1.getSku(),
                                p1.getProductName(),
                                2 + (index % 5),
                                p1.getStandardPrice()
                        ));
                        req.addItem(new RequisitionItem(
                                p2.getProductId(),
                                p2.getSku(),
                                p2.getProductName(),
                                1 + (index % 3),
                                p2.getStandardPrice()
                        ));
                        return requisitionRepository.save(req);
                    });
            result.add(entity);
        }
        return result;
    }

    private void seedQuotations(List<Supplier> suppliers, List<PurchaseRequisition> requisitions) {
        String[] statuses = {"Pending Review", "Approved", "Rejected"};
        LocalDate baseDate = LocalDate.of(2026, 11, 3);

        for (int i = 1; i <= 20; i++) {
            String qtNo = String.format("QT-2026-%03d", i);
            if (quotationRepository.existsByQuotationNumber(qtNo)) {
                continue;
            }
            Supplier supplier = suppliers.get((i - 1) % suppliers.size());
            PurchaseRequisition req = requisitions.get((i - 1) % requisitions.size());
            LocalDate qtDate = baseDate.plusDays(i);
            LocalDate validityDate = qtDate.plusDays(25);
            BigDecimal amount = BigDecimal.valueOf(25000L + (i * 4250L));
            int deliveryDays = 5 + (i % 10);
            String status = statuses[(i - 1) % statuses.length];

            quotationRepository.save(new Quotation(
                    qtNo, supplier, req, qtDate, validityDate, amount, deliveryDays, status
            ));
        }
    }

    private void seedPurchaseOrders(List<Supplier> suppliers, List<PurchaseRequisition> requisitions) {
        String[] statuses = {"Open", "Delivered", "Approved", "In Transit"};
        LocalDate baseDate = LocalDate.of(2026, 11, 5);

        for (int i = 1; i <= 20; i++) {
            String poNo = String.format("PO-2026-%03d", i);
            if (purchaseOrderRepository.existsByPoNumber(poNo)) {
                continue;
            }
            Supplier supplier = suppliers.get((i - 1) % suppliers.size());
            PurchaseRequisition req = requisitions.get((i - 1) % requisitions.size());
            LocalDate orderDate = baseDate.plusDays(i);
            LocalDate expectedDelivery = orderDate.plusDays(12);
            BigDecimal totalAmount = BigDecimal.valueOf(24000L + (i * 4100L));
            String status = statuses[(i - 1) % statuses.length];

            purchaseOrderRepository.save(new PurchaseOrder(
                    poNo, supplier, req, orderDate, expectedDelivery, totalAmount, status
            ));
        }
    }
}
